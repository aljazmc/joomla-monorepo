<?php

/**
 * The page: its header, the component, the sidebar and the footer.
 *
 * @license GNU General Public License version 2 or later; see LICENSE.txt
 */

\defined('_JEXEC') or die;

/** @var Joomla\CMS\Document\HtmlDocument $this */
$this->getWebAssetManager()->registerAndUseStyle(
    'template.hello_monorepo',
    $this->baseurl . '/templates/' . $this->template . '/css/template.css'
);

?>
<!DOCTYPE html>
<html lang="<?php echo $this->language; ?>" dir="<?php echo $this->direction; ?>">
<head>
    <jdoc:include type="metas" />
    <jdoc:include type="styles" />
    <jdoc:include type="scripts" />
</head>
<body>
    <header>
        <jdoc:include type="modules" name="header" />
    </header>
    <main>
        <jdoc:include type="message" />
        <jdoc:include type="component" />
    </main>
    <aside>
        <jdoc:include type="modules" name="sidebar" />
    </aside>
    <footer>
        <jdoc:include type="modules" name="footer" />
    </footer>
</body>
</html>
