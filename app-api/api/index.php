<?php

// Get current time
$currentTime = date('c');

// Get PHP version
$phpVersion = phpversion();

// Read quotes from file
$quotesFile = __DIR__ . '/../data/quotes.txt';

if (!file_exists($quotesFile)) {
    http_response_code(404);
    echo json_encode(['error' => 'source file not found']);
    exit;
}

$quotes = file($quotesFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);

// Pick a random quote
$randomQuote = $quotes ? $quotes[array_rand($quotes)] : 'No quotes available';

// Prepare response
$response = [
    'time' => $currentTime,
    'php_version' => $phpVersion,
    'quote' => $randomQuote
];

// Output JSON
header('Content-Type: application/json');
echo json_encode($response);
