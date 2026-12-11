# Restaurant Database

База даних ресторан для курсового проєкту на MSSQL.

## Порядок запуску
1. restaurant_kursova.sql - створює таблиці
2. fill_restaurant_kursova.sql - наповнює тестовими даними
3. restaurant_kursova_constraints_test.sql - перевіряє обмеження
4. restaurant_kursova_select.sql - тестова вибірка даних
5. restaurant_kursova_temporal.sql - історичні таблиці
6. restaurant_kursova_procedures.sql - додає процедури
7. restaurant_kursova_procedures_test.sql - перевіряє процедури
8. restaurant_kursova_index.sql - експеримент з індексом

Експеримент з індексом створює через цикл WHILE 10000 записів, які потім тестуються, спершу без індексу, потім з індексом.