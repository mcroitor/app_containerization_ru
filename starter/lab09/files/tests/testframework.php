<?php

function message(string $type, string $message): void
{
    $time = date('Y-m-d H:i:s');
    echo "{$time} [{$type}] {$message}" . PHP_EOL;
}

function info(string $message): void
{
    message('INFO', $message);
}

function error(string $message): void
{
    message('ERROR', $message);
}

function assertExpression(bool $expression, string $pass = 'Pass', string $fail = 'Fail'): bool
{
    if ($expression) {
        info($pass);
        return true;
    }

    error($fail);
    return false;
}

class TestFramework
{
    private array $tests = [];
    private int $success = 0;
    private int $failed = 0;

    public function add(string $name, callable $test): void
    {
        $this->tests[$name] = $test;
    }

    public function run(): void
    {
        foreach ($this->tests as $name => $test) {
            info("Running test {$name}");
            if ($test()) {
                $this->success++;
            } else {
                $this->failed++;
            }
            info("End test {$name}");
        }
    }

    public function getResult(): string
    {
        return "{$this->success} / " . count($this->tests);
    }

    public function getFailed(): int
    {
        return $this->failed;
    }
}
