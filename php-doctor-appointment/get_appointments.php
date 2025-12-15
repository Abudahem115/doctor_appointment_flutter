<?php
include 'db.php';

header("Content-Type: application/json");

$user_id = $_GET['user_id'] ?? 1; // ดึง user_id จาก query string

$sql = "SELECT * FROM appointments WHERE user_id = '$user_id' ORDER BY appointment_date DESC";
$result = mysqli_query($conn, $sql);

$appointments = [];

while ($row = mysqli_fetch_assoc($result)) {
    $appointments[] = $row;
}

echo json_encode($appointments);

mysqli_close($conn);
