<?php

declare(strict_types=1);

/**
 * Wrapper for PDO database access.
 */
class Database
{
    private PDO $db;

    public function __construct(string $dsn, string $username, string $password)
    {
        $this->db = new PDO($dsn, $username, $password, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]);
    }

    public function Execute(string $sql, array $params = []): void
    {
        $statement = $this->db->prepare($sql);
        $statement->execute($params);
    }

    public function Fetch(string $sql, array $params = []): array
    {
        $statement = $this->db->prepare($sql);
        $statement->execute($params);

        return $statement->fetchAll();
    }

    public function Create(string $table, array $data): int
    {
        $table = $this->identifier($table);
        $columns = array_keys($data);
        $placeholders = [];

        foreach ($columns as $index => $column) {
            $columns[$index] = $this->identifier((string) $column);
            $placeholders[] = ':value' . $index;
        }

        $sql = sprintf(
            'INSERT INTO %s (%s) VALUES (%s)',
            $table,
            implode(', ', $columns),
            implode(', ', $placeholders)
        );

        $params = [];
        foreach (array_values($data) as $index => $value) {
            $params['value' . $index] = $value;
        }

        $this->Execute($sql, $params);

        return (int) $this->db->lastInsertId();
    }

    public function Read(string $table, string|int $id): array
    {
        $table = $this->identifier($table);
        $sql = sprintf('SELECT * FROM %s WHERE id = :id LIMIT 1', $table);

        return $this->Fetch($sql, ['id' => $id]);
    }

    public function Update(string $table, string|int $id, array $data): void
    {
        $table = $this->identifier($table);
        $assignments = [];
        $params = ['id' => $id];
        $index = 0;

        foreach ($data as $column => $value) {
            $assignments[] = $this->identifier((string) $column) . ' = :value' . $index;
            $params['value' . $index] = $value;
            $index++;
        }

        $sql = sprintf(
            'UPDATE %s SET %s WHERE id = :id',
            $table,
            implode(', ', $assignments)
        );

        $this->Execute($sql, $params);
    }

    public function Delete(string $table, string|int $id): void
    {
        $table = $this->identifier($table);
        $sql = sprintf('DELETE FROM %s WHERE id = :id', $table);
        $this->Execute($sql, ['id' => $id]);
    }

    public function Count(string $table): int
    {
        $table = $this->identifier($table);
        $rows = $this->Fetch(sprintf('SELECT COUNT(*) AS cnt FROM %s', $table));

        return (int) ($rows[0]['cnt'] ?? 0);
    }

    private function identifier(string $name): string
    {
        if (!preg_match('/^[A-Za-z_][A-Za-z0-9_]*$/', $name)) {
            throw new InvalidArgumentException('Invalid SQL identifier: ' . $name);
        }

        return '`' . $name . '`';
    }
}
