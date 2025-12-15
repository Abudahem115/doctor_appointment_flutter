<?php
$host = "localhost";
$user = "root"; // اسم المستخدم الافتراضي لـ XAMPP
$password = ""; // بدون كلمة مرور في XAMPP
$database = "doctor_appointment";

$conn = new mysqli($host, $user, $password, $database);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
?>
