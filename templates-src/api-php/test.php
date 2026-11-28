<?php
$out = shell_exec('php index.php');
exit(strpos($out, '"ok":true') !== false ? 0 : 1);
