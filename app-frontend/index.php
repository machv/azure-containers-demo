<?php
// Simple Hello World PHP app for Docker
header('Content-Type: text/html; charset=utf-8');

// Routing logic for two extra pages
$page = $_GET['page'] ?? '';
if ($page === 'env') {
    echo '<h2>Environment Variables</h2><pre>';
    $env = $_ENV;
    ksort($env);
    foreach ($env as $key => $value) {
        echo htmlspecialchars($key) . ' = ' . htmlspecialchars($value) . "\n";
    }
    echo '</pre><p><a href="./">Back to main</a></p>';
    exit;
}
if ($page === 'phpinfo') {
    echo '<h2>PHP Info</h2>';
    echo '<p><a href="./">Back to main</a></p>';
    phpinfo();
    exit;
}

if ($page === 'api') {
    echo '<h2>Backend API</h2>';
    echo '<p>This page calls backend API service (if defined in environment variable).</p>';
    $apiEndpoint = $_ENV['API_ENDPOINT'] ?? '';
    if (!$apiEndpoint) {
      echo '<p style="color:red">API_ENDPOINT environment variable not set.</p>';
    } else {
      $response = @file_get_contents($apiEndpoint);
      if ($response === false) {
        echo '<p style="color:red">Failed to fetch API endpoint.</p>';
      } else {
        $json = json_decode($response, true);
        if (isset($json['quote'])) {
          echo '<b>' . htmlspecialchars($json['quote']) . '</b><br>';
        } else {
          echo '<p style="color:red">No "quote" field in API response.</p>';
        }
        echo '<pre>' . htmlspecialchars($response) . '</pre>';
      }
    }
    echo '<p><a href="./">Back to main</a></p>';
    exit;
}
?>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Hello from PHP</title>
  <style>body{font-family:system-ui,-apple-system,Segoe UI,Roboto,Helvetica,Arial,sans-serif;margin:2rem}</style>
</head>
<body>
  <h1>Frontend demo</h1>
  <p>This is a minimal PHP application running inside a Docker container.</p>
  <p style="font-size: 8pt"><?php echo $_ENV['CONTAINER_RUNTIME']; ?></p>
  <p>Server time: <?php echo date('Y-m-d H:i:s'); ?></p>
  <ul>
    <li><a href="?page=api">Call backend API service</a></li>  
    <li><a href="?page=env">Show all environment variables</a></li>
    <li><a href="?page=phpinfo">Show phpinfo()</a></li>
  </ul>
</body>
</html>
