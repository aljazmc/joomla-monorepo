<?php

/**
 * The service provider of the plugin, which Joomla loads it by.
 *
 * @license GNU General Public License version 2 or later; see LICENSE.txt
 */

\defined('_JEXEC') or die;

use Joomla\CMS\Extension\PluginInterface;
use Joomla\CMS\Factory;
use Joomla\CMS\Plugin\PluginHelper;
use Joomla\DI\Container;
use Joomla\DI\ServiceProviderInterface;
use Monorepo\Plugin\Content\HelloMonorepo\Extension\HelloMonorepo;

return new class () implements ServiceProviderInterface {
    public function register(Container $container): void
    {
        $container->set(
            PluginInterface::class,
            $container->lazy(HelloMonorepo::class, function (Container $container) {
                $plugin = new HelloMonorepo((array) PluginHelper::getPlugin('content', 'hellomonorepo'));
                $plugin->setApplication(Factory::getApplication());

                return $plugin;
            })
        );
    }
};
