<?php
header("Content-Type: application/json");
include "db.php"; // Ensure this file exists and has a valid DB connection

$method = $_SERVER['REQUEST_METHOD'];

if ($method == "GET") {
    $result = $conn->query("SELECT * FROM doctors");
    $doctors = [];
    
    while ($row = $result->fetch_assoc()) {
        $doctors[] = $row;
    }

    if (!empty($doctors)) {
        echo json_encode(["status" => "success", "doctors" => $doctors]);
    } else {
        echo json_encode(["status" => "error", "message" => "No doctors found"]);
    }
} 

elseif ($method == "POST") {
    $data = json_decode(file_get_contents("php://input"), true);
    
    if (!isset($data['name'], $data['email'], $data['specialization'], $data['phone'], $data['profile_picture'])) {
        echo json_encode(["status" => "error", "message" => "Missing required fields"]);
        exit();
    }

    $stmt = $conn->prepare("INSERT INTO doctors (name, email, specialization, phone, profile_picture) VALUES (?, ?, ?, ?, ?)");
    $stmt->bind_param("sssss", $data['name'], $data['email'], $data['specialization'], $data['phone'], $data['profile_picture']);

    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Doctor added successfully"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Failed to add doctor"]);
    }
    $stmt->close();
}

if ($method == "PUT") {
    // Read JSON input data
    $data = json_decode(file_get_contents("php://input"), true);
    
    // Check if required fields are provided
    if (isset($data['id'], $data['name'], $data['email'], $data['specialization'], $data['phone'], $data['profile_picture'])) {
        // Prepare SQL statement to prevent SQL injection
        $stmt = $conn->prepare("UPDATE doctors SET name = ?, email = ?, specialization = ?, phone = ?, profile_picture = ? WHERE id = ?");
        $stmt->bind_param("sssssi", $data['name'], $data['email'], $data['specialization'], $data['phone'], $data['profile_picture'], $data['id']);

        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => "Doctor updated successfully"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Failed to update doctor"]);
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Invalid input"]);
    }
}

if ($method == "DELETE") {
    // Get the doctor ID from the request
    if (isset($_GET['id'])) {
        $id = $_GET['id'];

        // Delete doctor from the database
        $stmt = $conn->prepare("DELETE FROM doctors WHERE id = ?");
        $stmt->bind_param("i", $id);

        if ($stmt->execute()) {
            echo json_encode(["status" => "success", "message" => "Doctor deleted"]);
        } else {
            echo json_encode(["status" => "error", "message" => "Failed to delete doctor"]);
        }
    } else {
        echo json_encode(["status" => "error", "message" => "Doctor ID is required"]);
    }
}

// ✅ Always close the database connection
$conn->close();
?>
