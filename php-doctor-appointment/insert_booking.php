<?php
include 'db.php';

$data = json_decode(file_get_contents("php://input"));

if (!$data) {
    echo json_encode(["status" => "error", "message" => "Invalid JSON input"]);
    exit;
}

$doctor_id = $data->doctor_id ?? 0;
$doctor_name = $data->doctor_name ?? '';
$date = $data->appointment_date ?? '';
$time = $data->appointment_time ?? '';
$user_id = $data->user_id ?? 0;

$sql = "INSERT INTO appointments (doctor_id, doctor_name, appointment_date, appointment_time, user_id)
        VALUES ('$doctor_id', '$doctor_name', '$date', '$time', '$user_id')";

if (mysqli_query($conn, $sql)) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "message" => mysqli_error($conn)]);
}

mysqli_close($conn);
