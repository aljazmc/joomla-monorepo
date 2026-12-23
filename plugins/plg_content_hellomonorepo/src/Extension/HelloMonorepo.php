<?php

/**
 * @license GNU General Public License version 2 or later; see LICENSE.txt
 */

namespace Monorepo\Plugin\Content\HelloMonorepo\Extension;

use Joomla\CMS\Event\Content\ContentPrepareEvent;
use Joomla\CMS\Plugin\CMSPlugin;
use Joomla\Event\SubscriberInterface;

\defined('_JEXEC') or die;

/**
 * Replaces {hello} in the content that Joomla prepares, such as articles.
 */
final class HelloMonorepo extends CMSPlugin implements SubscriberInterface
{
    public static function getSubscribedEvents(): array
    {
        return ['onContentPrepare' => 'onContentPrepare'];
    }

    public function onContentPrepare(ContentPrepareEvent $event): void
    {
        $item = $event->getItem();
        if (\is_object($item) && isset($item->text) && str_contains($item->text, Greeting::TAG)) {
            $item->text = Greeting::replace($item->text);
        }
    }
}
