<?php

require_once __DIR__ . '/testframework.php';
require_once __DIR__ . '/../html/config.php';
require_once __DIR__ . '/../html/modules/database.php';
require_once __DIR__ . '/../html/modules/page.php';

$testFramework = new TestFramework();
$testSlug = 'test-page-' . bin2hex(random_bytes(4));
$testId = 0;

function testDbConnection(): bool
{
    global $config;

    try {
        new Database($config['db']['dsn'], $config['db']['username'], $config['db']['password']);
        return true;
    } catch (Throwable $exception) {
        error($exception->getMessage());
        return false;
    }
}

function testDbCount(): bool
{
    global $config;

    $db = new Database($config['db']['dsn'], $config['db']['username'], $config['db']['password']);
    return assertExpression($db->Count('pages') >= 3, 'Count is at least 3', 'Count is less than 3');
}

function testDbCreate(): bool
{
    global $config, $testSlug, $testId;

    $db = new Database($config['db']['dsn'], $config['db']['username'], $config['db']['password']);
    $testId = $db->Create('pages', [
        'slug' => $testSlug,
        'title' => 'Test page',
        'content' => 'Test content',
    ]);

    return assertExpression($testId > 0, 'Record created', 'Record was not created');
}

function testDbRead(): bool
{
    global $config, $testId;

    $db = new Database($config['db']['dsn'], $config['db']['username'], $config['db']['password']);
    $rows = $db->Read('pages', $testId);

    return assertExpression(
        isset($rows[0]['title']) && $rows[0]['title'] === 'Test page',
        'Record read',
        'Record was not read'
    );
}

function testDbUpdate(): bool
{
    global $config, $testId;

    $db = new Database($config['db']['dsn'], $config['db']['username'], $config['db']['password']);
    $db->Update('pages', $testId, ['title' => 'Updated page']);
    $rows = $db->Read('pages', $testId);

    return assertExpression(
        isset($rows[0]['title']) && $rows[0]['title'] === 'Updated page',
        'Record updated',
        'Record was not updated'
    );
}

function testDbDelete(): bool
{
    global $config, $testId;

    $db = new Database($config['db']['dsn'], $config['db']['username'], $config['db']['password']);
    $db->Delete('pages', $testId);
    $rows = $db->Read('pages', $testId);

    return assertExpression($rows === [], 'Record deleted', 'Record was not deleted');
}

function testPageRender(): bool
{
    $page = new Page(__DIR__ . '/../html/templates/index.tpl');
    $html = $page->Render([
        'site-name' => 'Test site',
        'title' => 'Test title',
        'content' => 'Test content',
    ]);

    return assertExpression(
        str_contains($html, 'Test site') && str_contains($html, 'Test title'),
        'Page rendered',
        'Page was not rendered'
    );
}

$testFramework->add('Database connection', 'testDbConnection');
$testFramework->add('Database count', 'testDbCount');
$testFramework->add('Database create', 'testDbCreate');
$testFramework->add('Database read', 'testDbRead');
$testFramework->add('Database update', 'testDbUpdate');
$testFramework->add('Database delete', 'testDbDelete');
$testFramework->add('Page render', 'testPageRender');

$testFramework->run();

echo $testFramework->getResult() . PHP_EOL;

if ($testFramework->getFailed() > 0) {
    exit(1);
}
