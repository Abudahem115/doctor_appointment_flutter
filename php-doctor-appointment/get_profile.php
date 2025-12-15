<?php
// ✅ Ensure session is started
if (session_status() == PHP_SESSION_NONE) {
    session_start();
}

include 'db.php';
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

// ✅ Debugging: Check session data
if (!isset($_SESSION["user_id"])) {
    echo json_encode(["status" => "error", "message" => "User not logged in", "debug_session" => $_SESSION]);
    exit();
}

$user_id = $_SESSION["user_id"];

// ✅ Fetch User Data from Database
$stmt = $conn->prepare("SELECT id, name, email, role, profile_picture FROM users WHERE id = ?");
$stmt->bind_param("i", $user_id);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    $user = $result->fetch_assoc();
    echo json_encode(["status" => "success", "user" => $user]);
} else {
    echo json_encode(["status" => "error", "message" => "User not found"]);
}

$stmt->close();
$conn->close();
?>
