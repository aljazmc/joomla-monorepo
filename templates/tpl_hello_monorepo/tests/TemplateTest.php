<?php

final class TemplateTest extends PHPUnit\Framework\TestCase
{
    /** Each position of the manifest is in the page, and the page loads its stylesheet. */
    public function testPositions(): void
    {
        $folder = dirname(__DIR__);
        $manifest = simplexml_load_file("$folder/templateDetails.xml");
        $page = file_get_contents("$folder/index.php");

        $this->assertNotEmpty($manifest->positions->position);
        foreach ($manifest->positions->position as $position) {
            $this->assertStringContainsString("<jdoc:include type=\"modules\" name=\"$position\" />", $page);
        }
        $this->assertStringContainsString('<jdoc:include type="component" />', $page);
        $this->assertStringContainsString("'/css/template.css'", $page);
        $this->assertFileExists("$folder/css/template.css");
    }
}
