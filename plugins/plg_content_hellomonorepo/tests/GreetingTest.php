<?php

require __DIR__ . '/../src/Extension/Greeting.php';

use Monorepo\Plugin\Content\HelloMonorepo\Extension\Greeting;

final class GreetingTest extends PHPUnit\Framework\TestCase
{
    public function testReplace(): void
    {
        $this->assertSame(
            '<p><span class="hello">Hello from joomla-monorepo!</span> and goodbye</p>',
            Greeting::replace('<p>{hello} and goodbye</p>')
        );
        $this->assertSame('no tag', Greeting::replace('no tag'));
    }

    /** The plugin listens to onContentPrepare, and the manifest names its element. */
    public function testThePluginListens(): void
    {
        $plugin = file_get_contents(__DIR__ . '/../src/Extension/HelloMonorepo.php');
        $manifest = simplexml_load_file(__DIR__ . '/../hellomonorepo.xml');
        $this->assertStringContainsString("'onContentPrepare' => 'onContentPrepare'", $plugin);
        $this->assertSame('hellomonorepo', (string) $manifest->files->folder[0]['plugin']);
    }
}
