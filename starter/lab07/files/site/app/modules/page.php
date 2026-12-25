<?php

declare(strict_types=1);

class Page
{
    private string $template;

    public function __construct(string $template)
    {
        $this->template = $template;
    }

    public function Render(array $data): string
    {
        $content = (string) file_get_contents($this->template);

        foreach ($data as $key => $value) {
            $content = str_replace(
                '{{ ' . $key . ' }}',
                (string) $value,
                $content
            );
        }

        return $content;
    }
}
