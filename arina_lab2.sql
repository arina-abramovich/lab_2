ALTER TABLE rounds
ALTER COLUMN start_x TYPE TEXT USING start_x::TEXT;
 
ALTER TABLE rounds
ALTER COLUMN start_y TYPE TEXT USING start_y::TEXT;

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_name = 'rounds'
AND column_name IN ('start_x', 'start_y');

-- =========================================
-- ПРАКТИЧЕСКАЯ РАБОТА №2, ВАРИАНТ 36
-- =========================================
 
-- ЗАДАНИЕ 1
-- Раунды продолжительностью больше 30 минут,
-- в которых были отключения пользователей
 
SELECT r.*
FROM rounds r
WHERE r.duration_minutes > 30
AND EXISTS (
    SELECT 1
    FROM rounds_results rr
    WHERE rr.round_id = r.round_id
    AND rr.disconnected = TRUE
);
 
-- ЗАДАНИЕ 2
-- Раунды, в которых не было победивших команд
 
SELECT r.*
FROM rounds r
WHERE NOT EXISTS (
    SELECT 1
    FROM rounds_results rr
    WHERE rr.round_id = r.round_id
    AND rr.team_won = TRUE
);
 
-- ЗАДАНИЕ 3
-- Создание таблицы с данными первого запроса и итогами раундов
 
DROP TABLE IF EXISTS rounds_with_disconnects;
 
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
INTO rounds_with_disconnects
FROM rounds r
JOIN rounds_results rr
    ON r.round_id = rr.round_id
WHERE r.duration_minutes > 30
AND EXISTS (
    SELECT 1
    FROM rounds_results rr2
    WHERE rr2.round_id = r.round_id
    AND rr2.disconnected = TRUE
);
 
-- ЗАДАНИЕ 4
-- Добавление раундов, завершившихся с 22:00 до 23:30
 
INSERT INTO rounds_with_disconnects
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
LEFT JOIN rounds_results rr
    ON r.round_id = rr.round_id
WHERE (r.start_time + r.duration_minutes * INTERVAL '1 minute')::TIME
    BETWEEN TIME '22:00:00' AND TIME '23:30:00'
AND NOT EXISTS (
    SELECT 1
    FROM rounds_with_disconnects t
    WHERE t.round_id = r.round_id
    AND t.character_id IS NOT DISTINCT FROM rr.character_id
    AND t.user_id IS NOT DISTINCT FROM rr.user_id
);
 
-- ЗАДАНИЕ 5
-- Изменение локации раундов, проводившихся в выходные
 
UPDATE rounds
SET location = 'базовую'
WHERE EXTRACT(ISODOW FROM start_time) IN (6, 7);
 
-- ЗАДАНИЕ 6
-- Удаление раундов с некорректными координатами
DELETE FROM rounds_with_disconnects
WHERE start_x !~ '^[0-9]{2}\.[0-9]{2}$'
   OR start_y !~ '^[0-9]{2}\.[0-9]{2}$';
 
SELECT * FROM rounds_with_disconnects;
 
 
SELECT * FROM rounds_with_disconnects;
 
-- ЗАДАНИЕ 7
-- Общее количество страйков в победивших командах для каждого раунда
 
SELECT
    r.round_id,
    COALESCE(SUM(rr.strikes), 0) AS total_strikes
FROM rounds r
LEFT JOIN rounds_results rr
    ON r.round_id = rr.round_id
    AND rr.team_won = TRUE
GROUP BY r.round_id
ORDER BY r.round_id;
 
-- ПРОВЕРКА ТАБЛИЦЫ РАУНДОВ
 
SELECT * FROM rounds;
 
-- ПРОВЕРКА ИТОГОВ РАУНДОВ
 
SELECT * FROM rounds_results;
 
-- ПРОВЕРКА СОЗДАННОЙ ТАБЛИЦЫ
 
SELECT * FROM rounds_with_disconnects;
 
--
