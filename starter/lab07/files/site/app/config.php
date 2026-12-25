<?php

declare(strict_types=1);

$config = [
    'db' => [
        'dsn' => sprintf(
            'mysql:host=%s;dbname=%s;charset=utf8mb4',
            getenv('DB_HOST') ?: 'database',
            getenv('DB_NAME') ?: 'mysite'
        ),
        'username' => getenv('DB_USER') ?: 'app',
        'password' => getenv('DB_PASSWORD') ?: 'app_password',
    ],
    'site' => [
        'name' => 'mysite',
        'description' => 'Учебный сайт курса «Виртуализация и контейнеризация»',
    ],
];

$passwordFile = getenv('DB_PASSWORD_FILE');
if (is_string($passwordFile) && $passwordFile !== '' && is_readable($passwordFile)) {
    $config['db']['password'] = trim((string) file_get_contents($passwordFile));
}

return $config;
