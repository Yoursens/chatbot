<?php
require_once 'db.php';

// Fetch stats
$userCount = $pdo->query("SELECT COUNT(*) FROM users")->fetchColumn() ?: 0;
$chatCount = $pdo->query("SELECT COUNT(*) FROM chat_sessions")->fetchColumn() ?: 0;
$logCount = $pdo->query("SELECT COUNT(*) FROM logs")->fetchColumn() ?: 0;

// Fetch recent users
$recentUsers = $pdo->query("SELECT * FROM users ORDER BY created_at DESC LIMIT 5")->fetchAll();

// Fetch recent chats (Join on firebase_id)
$recentChats = $pdo->query("SELECT s.*, u.name as user_name FROM chat_sessions s LEFT JOIN users u ON s.user_id = u.firebase_id ORDER BY s.updated_at DESC LIMIT 5")->fetchAll();
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Chatbot Admin Dashboard</title>
    <link rel="stylesheet" href="style.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>
    <div class="sidebar">
        <div class="logo">NeuralChat Admin</div>
        <nav>
            <a href="index.php" class="active">Dashboard</a>
            <a href="users.php">Users</a>
            <a href="chats.php">Chats</a>
            <a href="logs.php">Logs</a>
        </nav>
    </div>

    <main>
        <header>
            <h1>Dashboard Overview</h1>
            <div class="user-profile">Admin Panel</div>
        </header>

        <div class="stats-grid">
            <div class="stat-card">
                <h3>Total Registered Users</h3>
                <div class="value"><?php echo $userCount; ?></div>
            </div>
            <div class="stat-card">
                <h3>Total Conversations</h3>
                <div class="value"><?php echo $chatCount; ?></div>
            </div>
            <div class="stat-card">
                <h3>Activity Logs</h3>
                <div class="value"><?php echo $logCount; ?></div>
            </div>
        </div>

        <div class="content-grid">
            <div class="panel">
                <h2>Recent Cloud Accounts</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Joined</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach($recentUsers as $user): ?>
                        <tr>
                            <td><?php echo htmlspecialchars($user['name']); ?></td>
                            <td><?php echo htmlspecialchars($user['email']); ?></td>
                            <td><?php echo date('M d, Y', strtotime($user['created_at'])); ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>

            <div class="panel">
                <h2>Recent Cloud Chats</h2>
                <table>
                    <thead>
                        <tr>
                            <th>User</th>
                            <th>Topic</th>
                            <th>Last Active</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach($recentChats as $chat): ?>
                        <tr>
                            <td><?php echo htmlspecialchars($chat['user_name'] ?? 'Cloud User'); ?></td>
                            <td><?php echo htmlspecialchars($chat['title']); ?></td>
                            <td><?php echo date('H:i A', strtotime($chat['updated_at'])); ?></td>
                        </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</body>
</html>
