<?php
return (new PhpCsFixer\Config())
    ->setRules(['@PER-CS' => true])
    ->setUsingCache(false)
    ->setParallelConfig(PhpCsFixer\Runner\Parallel\ParallelConfigFactory::sequential());
