<?php

require __DIR__ . '/../src/Dispatcher/Greeting.php';

use Monorepo\Module\HelloMonorepo\Site\Dispatcher\Greeting;

final class GreetingTest extends PHPUnit\Framework\TestCase
{
    public function testHello(): void
    {
        $this->assertSame('Hello from joomla-monorepo!', Greeting::for());
        $this->assertSame('Hello, Ana, from joomla-monorepo!', Greeting::for(' Ana '));
    }

    /** The layout prints the greeting of the dispatcher, escaped. */
    public function testTheLayoutSaysIt(): void
    {
        $dispatcher = file_get_contents(__DIR__ . '/../src/Dispatcher/Dispatcher.php');
        $layout = file_get_contents(__DIR__ . '/../tmpl/default.php');
        $this->assertStringContainsString("\$data['greeting'] = Greeting::for();", $dispatcher);
        $this->assertStringContainsString('htmlspecialchars($greeting', $layout);
    }
}
