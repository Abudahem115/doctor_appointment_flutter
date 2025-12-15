<?php
include 'db.php';
header("Content-Type: application/json");

// Enable debugging
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Read raw input
$json = file_get_contents("php://input");
$data = json_decode($json, true);

// Debugging: Check if JSON input exists
if (!$data) {
    echo json_encode(["status" => "error", "message" => "No raw input received"]);
    exit();
}

// Extract data safely
$name = isset($data['name']) ? trim($data['name']) : null;
$email = isset($data['email']) ? trim($data['email']) : null;
$password = isset($data['password']) ? trim($data['password']) : null;
$role = isset($data['role']) ? trim($data['role']) : "user"; // Default to "user" if not provided

if (!$name || !$email || !$password) {
    echo json_encode(["status" => "error", "message" => "Missing required fields"]);
    exit();
}

// Validate email format
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    echo json_encode(["status" => "error", "message" => "Invalid email format"]);
    exit();
}

// Hash the password securely
$hashed_password = password_hash($password, PASSWORD_DEFAULT);

// Check if email already exists
$check = $conn->prepare("SELECT id FROM users WHERE email = ?");
$check->bind_param("s", $email);
$check->execute();
$check->store_result();

if ($check->num_rows > 0) {
    echo json_encode(["status" => "error", "message" => "Email already registered"]);
    exit();
}

// Insert user into the database with role
$stmt = $conn->prepare("INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)");
$stmt->bind_param("ssss", $name, $email, $hashed_password, $role);

if ($stmt->execute()) {
    echo json_encode(["status" => "success", "message" => "User registered successfully"]);
} else {
    echo json_encode(["status" => "error", "message" => "Registration failed"]);
}

// Close statements and connection
$stmt->close();
$check->close();
$conn->close();
?>
