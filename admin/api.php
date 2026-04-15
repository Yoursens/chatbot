<?php
require_once 'db.php';

header('Content-Type: application/json');

$action = $_POST['action'] ?? '';

if ($action == 'sync_user') {
    $firebase_id = $_POST['firebase_id'];
    $name = $_POST['name'];
    $email = $_POST['email'];
    $avatar_url = $_POST['avatar_url'];

    $stmt = $pdo->prepare("INSERT INTO users (firebase_id, name, email, avatar_url)
                           VALUES (?, ?, ?, ?)
                           ON DUPLICATE KEY UPDATE name=?, email=?, avatar_url=?");
    $stmt->execute([$firebase_id, $name, $email, $avatar_url, $name, $email, $avatar_url]);

    log_action($pdo, "User Login/Sync", "User $email synced from Firebase");
    echo json_encode(['status' => 'success']);
}

elseif ($action == 'sync_chat') {
    $session_id = $_POST['session_id'];
    $user_id = $_POST['user_id']; // firebase_id
    $title = $_POST['title'];
    $metadata = $_POST['metadata'];

    $stmt = $pdo->prepare("INSERT INTO chat_sessions (id, user_id, title, metadata)
                           VALUES (?, ?, ?, ?)
                           ON DUPLICATE KEY UPDATE title=?, metadata=?");
    $stmt->execute([$session_id, $user_id, $title, $metadata, $title, $metadata]);

    echo json_encode(['status' => 'success']);
}

elseif ($action == 'sync_message') {
    $id = $_POST['id'];
    $session_id = $_POST['session_id'];
    $content = $_POST['content'];
    $role = $_POST['role'];
    $image_path = $_POST['image_path'] ?? null;

    $stmt = $pdo->prepare("INSERT INTO messages (id, session_id, content, role, image_path)
                           VALUES (?, ?, ?, ?, ?)");
    $stmt->execute([$id, $session_id, $content, $role, $image_path]);

    echo json_encode(['status' => 'success']);
}

function log_action($pdo, $action, $details) {
    $stmt = $pdo->prepare("INSERT INTO logs (action, details) VALUES (?, ?)");
    $stmt->execute([$action, $details]);
}
?>
