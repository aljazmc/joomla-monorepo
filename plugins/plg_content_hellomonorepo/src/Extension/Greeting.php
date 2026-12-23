<?php

/**
 * @license GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Monorepo\Plugin\Content\HelloMonorepo\Extension;

/**
 * The {hello} of a text, which needs nothing of Joomla, so its test does not either.
 */
final class Greeting
{
    public const TAG = '{hello}';

    /**
     * The text with each {hello} replaced by the greeting.
     */
    public static function replace(string $text): string
    {
        return str_replace(self::TAG, '<span class="hello">Hello from joomla-monorepo!</span>', $text);
    }
}
