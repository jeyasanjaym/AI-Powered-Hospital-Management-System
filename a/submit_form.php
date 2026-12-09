<?php
include 'db_connection.php';

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $fullName = trim($_POST['fullName'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $phone = trim($_POST['phone'] ?? '');
    $address = trim($_POST['address'] ?? '');
    $dob = $_POST['dob'] ?? null;
    $insuranceType = trim($_POST['insuranceType'] ?? '');
    $medicalHistory = trim($_POST['medicalHistory'] ?? '');

    $stmt = $conn->prepare(
        "INSERT INTO insurance_applications
            (fullName, email, phone, address, dob, insuranceType, medicalHistory)
         VALUES (?, ?, ?, ?, ?, ?, ?)"
    );

    if (!$stmt) {
        die("Prepare failed: " . $conn->error);
    }

    $stmt->bind_param(
        "sssssss",
        $fullName,
        $email,
        $phone,
        $address,
        $dob,
        $insuranceType,
        $medicalHistory
    );

    if ($stmt->execute()) {
        echo "Application submitted successfully!";
    } else {
        echo "Error: " . $stmt->error;
    }

    $stmt->close();
    $conn->close();
}
?>
