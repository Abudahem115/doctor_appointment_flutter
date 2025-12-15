<?php
// ✅ Start session if not started
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

include 'db.php';
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json");

// ✅ Capture JSON POST Data
$data = json_decode(file_get_contents("php://input"), true);
$email = isset($data['email']) ? trim($data['email']) : null;
$password = isset($data['password']) ? trim($data['password']) : null;

// ✅ Validate Input
if (!$email || !$password) {
    echo json_encode(["status" => "error", "message" => "Missing email or password"]);
    exit();
}

// ✅ Fetch User from Database
$stmt = $conn->prepare("SELECT id, name, email, password, role FROM users WHERE email = ?");
$stmt->bind_param("s", $email);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows == 0) {
    echo json_encode(["status" => "error", "message" => "Email not found"]);
    exit();
}

$user = $result->fetch_assoc();

// ✅ Password Verification
if (!password_verify($password, $user['password'])) {
    echo json_encode(["status" => "error", "message" => "Invalid password"]);
    exit();
}

// ✅ Save User ID & Email in Session
$_SESSION["user_id"] = $user["id"];
$_SESSION["user_email"] = $user["email"];
$_SESSION["user_role"] = $user["role"];

// ✅ Success Response
echo json_encode([
    "status" => "success",
    "message" => "Login successful",
    "user" => [
        "id" => $user["id"],
        "name" => $user["name"],
        "email" => $user["email"],
        "role" => $user["role"]
    ]
]);

$stmt->close();
$conn->close();
?>
