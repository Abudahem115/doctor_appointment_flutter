<?php
include 'db.php';
header("Content-Type: application/json");

$sql = "SELECT id, name, email, role FROM users";  // Ensure you include 'role' if needed
$result = $conn->query($sql);

if ($result->num_rows > 0) {
    $users = [];
    while ($row = $result->fetch_assoc()) {
        $users[] = $row;
    }
    echo json_encode(["status" => "success", "users" => $users]);
} else {
    echo json_encode(["status" => "error", "message" => "No users found"]);
}
$conn->close();
?>
