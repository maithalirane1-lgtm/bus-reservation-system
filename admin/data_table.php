<?php
require_once __DIR__.'/../includes/functions.php';require_admin();
$sets=[
'bookings'=>['Bookings','SELECT b.booking_code,b.passenger_name,b.passenger_email,b.passenger_phone,b.total_amount,b.status,b.booked_at,r.source_city,r.destination_city,s.departure_at FROM bookings b JOIN schedules s ON s.id=b.schedule_id JOIN routes r ON r.id=s.route_id ORDER BY b.booked_at DESC'],
'payments'=>['Payments','SELECT p.transaction_ref,b.booking_code,p.amount,p.method,p.status,p.paid_at FROM payments p JOIN bookings b ON b.id=p.booking_id ORDER BY p.paid_at DESC'],
'cancellations'=>['Cancellations','SELECT c.id,b.booking_code,u.full_name,c.reason,c.refund_amount,c.status,c.cancelled_at FROM cancellations c JOIN bookings b ON b.id=c.booking_id JOIN users u ON u.id=c.user_id ORDER BY c.cancelled_at DESC'],
'users'=>['Customers','SELECT id,full_name,email,phone,role,created_at FROM users ORDER BY created_at DESC'],
'reviews'=>['Reviews','SELECT v.id,u.full_name,r.source_city,r.destination_city,v.rating,v.comment,v.created_at FROM reviews v JOIN users u ON u.id=v.user_id JOIN schedules s ON s.id=v.schedule_id JOIN routes r ON r.id=s.route_id ORDER BY v.created_at DESC'],
'seats'=>['Seat inventory','SELECT s.id,b.bus_name,s.seat_number,s.seat_class FROM seats s JOIN buses b ON b.id=s.bus_id ORDER BY b.bus_name,s.seat_number']
];$key=$admin_table??'bookings';[$title,$sql]=$sets[$key];$rows=$pdo->query($sql)->fetchAll();page_start('Manage '.$title); ?><h1 class="h3 fw-bold mb-4">Manage <?=e($title)?></h1><div class="panel table-responsive"><table class="table table-hover align-middle"><thead><tr><?php foreach(array_keys($rows[0]??['No records'=>'']) as $c):?><th><?=e(ucwords(str_replace('_',' ',$c)))?></th><?php endforeach ?></tr></thead><tbody><?php foreach($rows as $row):?><tr><?php foreach($row as $value):?><td><?=e($value)?></td><?php endforeach ?></tr><?php endforeach ?></tbody></table><?php if(!$rows):?><p>No records to show yet.</p><?php endif ?></div><?php page_end(); ?>
