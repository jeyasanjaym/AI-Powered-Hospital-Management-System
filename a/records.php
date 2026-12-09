<?php
include 'db_connection.php';

$registrations = $conn->query(
    "SELECT registration_id, full_name, email, phone_number, city, state, registered_at
     FROM registrations_info
     ORDER BY registered_at DESC"
);

$schedule = $conn->query(
    "SELECT doctor_name, department_name, patient_name, appointment_date, appointment_time, status
     FROM doctor_schedule
     ORDER BY appointment_date, appointment_time"
);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hospital records</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
    <div class="container py-4">
        <h1 class="mb-4">JM Hospital records</h1>

        <h2 class="h4">Registrations</h2>
        <table class="table table-striped bg-white">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Phone</th>
                    <th>City</th>
                    <th>State</th>
                    <th>Registered</th>
                </tr>
            </thead>
            <tbody>
                <?php if ($registrations && $registrations->num_rows > 0): ?>
                    <?php while ($row = $registrations->fetch_assoc()): ?>
                        <tr>
                            <td><?php echo (int) $row['registration_id']; ?></td>
                            <td><?php echo htmlspecialchars($row['full_name']); ?></td>
                            <td><?php echo htmlspecialchars($row['email']); ?></td>
                            <td><?php echo htmlspecialchars($row['phone_number']); ?></td>
                            <td><?php echo htmlspecialchars($row['city']); ?></td>
                            <td><?php echo htmlspecialchars($row['state']); ?></td>
                            <td><?php echo htmlspecialchars($row['registered_at']); ?></td>
                        </tr>
                    <?php endwhile; ?>
                <?php else: ?>
                    <tr><td colspan="7">No registrations yet.</td></tr>
                <?php endif; ?>
            </tbody>
        </table>

        <h2 class="h4 mt-4">Doctor schedule</h2>
        <table class="table table-striped bg-white">
            <thead>
                <tr>
                    <th>Doctor</th>
                    <th>Department</th>
                    <th>Patient</th>
                    <th>Date</th>
                    <th>Time</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <?php if ($schedule && $schedule->num_rows > 0): ?>
                    <?php while ($row = $schedule->fetch_assoc()): ?>
                        <tr>
                            <td><?php echo htmlspecialchars($row['doctor_name']); ?></td>
                            <td><?php echo htmlspecialchars($row['department_name']); ?></td>
                            <td><?php echo htmlspecialchars($row['patient_name']); ?></td>
                            <td><?php echo htmlspecialchars($row['appointment_date']); ?></td>
                            <td><?php echo htmlspecialchars($row['appointment_time']); ?></td>
                            <td><?php echo htmlspecialchars($row['status']); ?></td>
                        </tr>
                    <?php endwhile; ?>
                <?php else: ?>
                    <tr><td colspan="6">No appointments yet.</td></tr>
                <?php endif; ?>
            </tbody>
        </table>
    </div>
</body>
</html>
<?php $conn->close(); ?>
