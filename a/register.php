<?php
include 'db_connection.php';

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $full_name = trim($_POST['full_name'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $phone_number = trim($_POST['phone_number'] ?? '');
    $address = trim($_POST['address'] ?? '');
    $city = trim($_POST['city'] ?? '');
    $state = trim($_POST['state'] ?? '');

    $stmt = $conn->prepare(
        "INSERT INTO registrations_info (full_name, email, phone_number, address, city, state)
         VALUES (?, ?, ?, ?, ?, ?)"
    );

    if (!$stmt) {
        die("Prepare failed: " . $conn->error);
    }

    $stmt->bind_param("ssssss", $full_name, $email, $phone_number, $address, $city, $state);

    if ($stmt->execute()) {
        $stmt->close();
        $conn->close();
        header("Location: registration.html?success=1");
        exit();
    }

    echo "Error: " . $stmt->error;
    $stmt->close();
}

$conn->close();
?>
