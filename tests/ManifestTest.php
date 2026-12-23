<?php

/**
 * A universal test, for every module, plugin and template: the one in the folder $PACKAGE.
 */
final class ManifestTest extends PHPUnit\Framework\TestCase
{
    private const KINDS = ['modules' => 'module', 'plugins' => 'plugin', 'templates' => 'template'];

    public function testManifest(): void
    {
        $folder = getenv('PACKAGE');
        $this->assertNotFalse($folder, 'PACKAGE names no extension');
        $kind = self::KINDS[strtok($folder, '/')];
        $name = basename($folder);
        $manifest = simplexml_load_file($this->manifest($folder));

        $this->assertSame($kind, (string) $manifest['type']);
        $this->assertSame('upgrade', (string) $manifest['method'], 'so that a new version installs over the old');
        // its name is that of its folder, mod_<name>, plg_<group>_<element> or tpl_<name>
        $expected = match ($kind) {
            'module' => (string) $manifest->name,
            'plugin' => 'plg_' . $manifest['group'] . '_' . $manifest->files->folder[0]['plugin'],
            'template' => 'tpl_' . $manifest->name,
        };
        $this->assertSame($expected, $name);
        $this->assertStringStartsWith('GNU General Public License version 2 or later', (string) $manifest->license);
        $this->assertNotEmpty((string) $manifest->description);
    }

    /** Every file and folder of the manifest is there, and nothing else, but the tests. */
    public function testFiles(): void
    {
        $folder = getenv('PACKAGE');
        $manifest = simplexml_load_file($this->manifest($folder));
        $listed = [basename($this->manifest($folder))];
        foreach ($manifest->files->children() as $entry) {
            $this->assertFileExists("$folder/$entry");
            $listed[] = (string) $entry;
        }
        $present = array_diff(scandir($folder), ['.', '..', 'tests']);
        $this->assertEqualsCanonicalizing(array_values(array_unique($listed)), array_values($present));
    }

    /** The manifest: the XML file at the top of the folder with an <extension>. */
    private function manifest(string $folder): string
    {
        foreach (glob("$folder/*.xml") as $file) {
            if (simplexml_load_file($file)->getName() === 'extension') {
                return $file;
            }
        }
        $this->fail("no manifest in $folder");
    }
}
