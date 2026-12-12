<?php
return [
    'url' => env('GRAPH_API_URL', env('APP_ENV') === 'local' ? 'http://127.0.0.1:5000' : ''),
    'token' => env('GRAPH_API_TOKEN', ''),
];
