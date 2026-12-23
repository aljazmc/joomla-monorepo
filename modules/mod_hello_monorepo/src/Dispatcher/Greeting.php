<?php

/**
 * @license GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Monorepo\Module\HelloMonorepo\Site\Dispatcher;

/**
 * The greeting, which needs nothing of Joomla, so its test does not either.
 */
final class Greeting
{
    /**
     * The greeting for a name, or for everybody.
     */
    public static function for(string $name = ''): string
    {
        $name = trim($name);

        return $name === '' ? 'Hello from joomla-monorepo!' : "Hello, $name, from joomla-monorepo!";
    }
}
