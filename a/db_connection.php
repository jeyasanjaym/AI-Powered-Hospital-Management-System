<?php
$servername = "localhost";
$username = "root";
$password = "";
$dbname = "jm_hospital";

$conn = new mysqli($servername, $username, $password, $dbname);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error . ". Import a/sql/hospital_management.sql into MySQL first.");
}
?>
