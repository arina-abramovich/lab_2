-- ЗАДАНИЕ 1
-- Выбрать раунды длительностью больше 30 минут,
-- в которых были отключения пользователей.
 
SELECT
    r.round_id,
    r.location,
    r.start_time,
    r.duration_minutes,
    rr.user_id,
    rr.disconnected
FROM rounds r
JOIN rounds_results rr
    ON r.round_id = rr.round_id
WHERE r.duration_minutes > 30
  AND rr.disconnected = TRUE;
 
-- ЗАДАНИЕ 2
-- Выбрать раунды, в которых не было победивших команд.
 
SELECT
    r.*
FROM rounds r
WHERE NOT EXISTS (
    SELECT 1
    FROM rounds_results rr
    WHERE rr.round_id = r.round_id
      AND rr.team_won = TRUE
);
 
-- ЗАДАНИЕ 3
-- Создать таблицу с данными первого запроса
-- с указанием итогов раундов.
 
DROP TABLE IF EXISTS rounds_query1_results;
 
CREATE TABLE rounds_query1_results AS
SELECT
    r.round_id,
    r.location,
    r.start_time,
    r.duration_minutes,
    r.start_x,
    r.start_y,
    r.team_count,
    rr.character_id,
    rr.user_id,
    rr.experience_points,
    rr.team_rating,
    rr.strikes,
    rr.time_in_round,
    rr.team_won,
    rr.disconnected
FROM rounds r
JOIN rounds_results rr
    ON r.round_id = rr.round_id
WHERE r.duration_minutes > 30
  AND rr.disconnected = TRUE;
 
-- ЗАДАНИЕ 4
-- Добавить в таблицу все раунды,
-- завершившиеся с 22:00 до 23:30.
 
INSERT INTO rounds_query1_results (
    round_id,
    location,
    start_time,
    duration_minutes,
    start_x,
    start_y,
    team_count,
    character_id,
    user_id,
    experience_points,
    team_rating,
    strikes,
    time_in_round,
    team_won,
    disconnected
)
SELECT
    r.round_id,
    r.location,
    r.start_time,
    r.duration_minutes,
    r.start_x,
    r.start_y,
    r.team_count,
    rr.character_id,
    rr.user_id,
    rr.experience_points,
    rr.team_rating,
    rr.strikes,
    rr.time_in_round,
    rr.team_won,
    rr.disconnected
FROM rounds r
JOIN rounds_results rr
    ON r.round_id = rr.round_id
WHERE
    (r.start_time + r.duration_minutes * INTERVAL '1 minute')::time
    BETWEEN TIME '22:00' AND TIME '23:30'
    AND NOT EXISTS (
        SELECT 1
        FROM rounds_query1_results q
        WHERE q.round_id = r.round_id
          AND q.character_id = rr.character_id
          AND q.user_id = rr.user_id
    );
 
-- ЗАДАНИЕ 5
-- Всем раундам, проводившимся в выходные,
-- изменить локацию на «базовую».
 
UPDATE rounds_query1_results
SET location = 'базовая'
WHERE EXTRACT(ISODOW FROM start_time) IN (6, 7);
 
-- ЗАДАНИЕ 6
-- Удалить из созданной таблицы раунды
-- с некорректными координатами начала игры.
 
DELETE FROM rounds_query1_results
WHERE start_x = 9999
   OR start_y = 9999;
 
-- ЗАДАНИЕ 7
-- Посчитать общее количество страйков
-- в победивших командах для каждого раунда.
 
SELECT
    r.round_id,
    COALESCE(SUM(rr.strikes), 0) AS total_strikes
FROM rounds r
LEFT JOIN rounds_results rr
    ON r.round_id = rr.round_id
    AND rr.team_won = TRUE
GROUP BY r.round_id
ORDER BY r.round_id;