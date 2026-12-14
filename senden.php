<?php
// Anfrage aus dem Kontaktformular per E-Mail an Uno Autocare senden.
// Braucht ein Hosting mit PHP und mail() (z.B. Hostpoint, Infomaniak, Cyon).
// Antwortet immer mit JSON: {"ok":true} oder {"ok":false,"error":"..."}

header('Content-Type: application/json; charset=utf-8');
header('X-Content-Type-Options: nosniff');

$TO   = 'unoautocare@gmail.com';            // Empfänger der Anfragen
$FROM = 'website@unoautocare.ch';           // Absender: muss zur eigenen Domain gehören

function antwort($ok, $error = '', $code = 200) {
  http_response_code($code);
  echo json_encode($ok ? ['ok' => true] : ['ok' => false, 'error' => $error]);
  exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') antwort(false, 'Nur POST erlaubt.', 405);

// Spam-Falle: echte Besucher sehen dieses Feld nicht
if (!empty($_POST['website'])) antwort(true);

// Zu schnell abgeschickt (unter 3 Sekunden nach dem Laden) = vermutlich ein Bot
$t = isset($_POST['t']) ? (int) $_POST['t'] : 0;
if ($t > 0 && (time() * 1000 - $t) < 3000) antwort(true);

function feld($name, $max) {
  $v = isset($_POST[$name]) ? trim((string) $_POST[$name]) : '';
  $v = str_replace(["\r", "\0"], '', $v);
  return mb_substr($v, 0, $max, 'UTF-8');
}
function zeile($v) { return preg_replace('/\s+/u', ' ', $v); }   // keine Zeilenumbrüche (Header-Schutz)

$name    = zeile(feld('name', 120));
$phone   = zeile(feld('phone', 40));
$place   = zeile(feld('place', 80));
$car     = zeile(feld('car', 120));
$service = zeile(feld('service', 80));
$message = feld('message', 4000);

if ($name === '' || $phone === '') antwort(false, 'Bitte Name und Telefon angeben.', 422);
if (!preg_match('/^[0-9 +()\/.\-]{6,40}$/', $phone)) antwort(false, 'Bitte eine gültige Telefonnummer angeben.', 422);

$body = "Neue Anfrage über unoautocare.ch\n\n"
      . "Name:      $name\n"
      . "Telefon:   $phone\n"
      . ($place !== '' ? "Ort:       $place\n" : '')
      . ($car !== '' ? "Fahrzeug:  $car\n" : '')
      . "Leistung:  $service\n\n"
      . ($message !== '' ? "Nachricht:\n$message\n" : '');

$subject = '=?UTF-8?B?' . base64_encode("Offerte: $service – $name") . '?=';
$headers = implode("\r\n", [
  "From: Uno Autocare Website <$FROM>",
  'MIME-Version: 1.0',
  'Content-Type: text/plain; charset=UTF-8',
  'Content-Transfer-Encoding: 8bit',
]);

if (@mail($TO, $subject, $body, $headers, "-f$FROM")) antwort(true);
antwort(false, 'Senden fehlgeschlagen.', 500);
