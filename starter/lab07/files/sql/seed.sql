INSERT INTO pages (slug, title, content) VALUES
    ('home', 'Главная', 'Добро пожаловать на учебный сайт курса «Виртуализация и контейнеризация».'),
    ('about', 'О курсе', 'Проект mysite последовательно разворачивается в виртуальной машине и контейнерах Docker.'),
    ('contacts', 'Контакты', 'Учебный проект. Контактные данные добавляются студентом.')
ON DUPLICATE KEY UPDATE
    title = VALUES(title),
    content = VALUES(content);
