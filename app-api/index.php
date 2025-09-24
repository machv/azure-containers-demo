<?php
// Simple Backend API PHP app for Docker
header('Content-Type: text/html; charset=utf-8');
?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Backend API</title>
  <style>body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Helvetica,Arial,sans-serif;margin:2rem}</style>
</head>
<body>
  <h1>Backend API</h1>
  <p>This is a minimal PHP application running inside a Docker container providing <a href="api/">API</a> to front end app.</p>
  <p>Server time: <?php echo date('Y-m-d H:i:s'); ?></p>
</body>
</html>
