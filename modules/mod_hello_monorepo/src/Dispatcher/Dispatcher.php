<?php

/**
 * @license GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Monorepo\Module\HelloMonorepo\Site\Dispatcher;

use Joomla\CMS\Dispatcher\AbstractModuleDispatcher;

\defined('_JEXEC') or die;

/**
 * Renders tmpl/default.php with the greeting.
 */
final class Dispatcher extends AbstractModuleDispatcher
{
    protected function getLayoutData(): array
    {
        $data = parent::getLayoutData();
        $data['greeting'] = Greeting::for();

        return $data;
    }
}
