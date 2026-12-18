/**
 * Provisionnement des comptes (Google Apps Script — à coller dans script.google.com, PAS sur GitHub Pages).
 * Paramètres du projet → Propriétés du script : SUPABASE_URL, SERVICE_KEY (clé secrète « service_role »), APP_URL.
 * 1) Renseignez l'e-mail de chaque technicien dans l'application (Administration).
 * 2) Exécutez previewNew (liste, n'envoie rien), puis sendNew.
 * Chaque nouvel utilisateur reçoit un mot de passe provisoire et doit le changer à sa première connexion.
 */
const P = PropertiesService.getScriptProperties();
function call(method, path, body) {
  const k = P.getProperty('SERVICE_KEY');
  const r = UrlFetchApp.fetch(P.getProperty('SUPABASE_URL') + path, {
    method, muteHttpExceptions: true, contentType: 'application/json',
    headers: { apikey: k, Authorization: 'Bearer ' + k },
    payload: body ? JSON.stringify(body) : undefined });
  if (r.getResponseCode() >= 300) throw new Error(r.getResponseCode() + ' ' + r.getContentText());
  const t = r.getContentText(); return t ? JSON.parse(t) : null;
}
function newPassword() {
  const a = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789', h = Utilities.getUuid().replace(/-/g, '');
  let p = ''; for (let i = 0; i < 12; i++) p += a[parseInt(h.substr(i * 2, 2), 16) % a.length]; return p;
}
function mail(t, pw) {
  const url = P.getProperty('APP_URL'), nl = t.language === 'NL';
  MailApp.sendEmail(t.email, nl ? 'Permanenties – je toegang' : 'Permanences – votre accès', nl
    ? `Hallo,\n\nJe toegang tot de permanentieplanning is aangemaakt.\n\nAdres: ${url}\nE-mail: ${t.email}\nTijdelijk wachtwoord: ${pw}\n\nBij je eerste aanmelding moet je dit wachtwoord wijzigen.\n`
    : `Bonjour,\n\nVotre accès au planning des permanences a été créé.\n\nAdresse : ${url}\nE-mail : ${t.email}\nMot de passe provisoire : ${pw}\n\nVous devrez le changer dès votre première connexion.\n`);
}
function provision(dry) {
  const techs = call('get', '/rest/v1/technicians?select=id,name,email,language&active=eq.true&email=not.is.null');
  const have = new Set(call('get', '/auth/v1/admin/users?per_page=1000').users.map(u => u.email.toLowerCase()));
  techs.filter(t => !have.has(t.email.toLowerCase())).forEach(t => {
    if (dry) return Logger.log('À créer : ' + t.name + ' <' + t.email + '>');
    const pw = newPassword();
    call('post', '/auth/v1/admin/users', { email: t.email, password: pw, email_confirm: true });
    call('patch', '/rest/v1/technicians?id=eq.' + t.id, { must_change: true });
    mail(t, pw); Logger.log('Envoyé : ' + t.email);
  });
}
function previewNew() { provision(true); }
function sendNew() { provision(false); }

// Réinitialiser le mot de passe d'une personne : renseignez l'e-mail puis exécutez resetOne.
const RESET_EMAIL = '';
function resetOne() {
  const e = RESET_EMAIL.toLowerCase();
  const u = call('get', '/auth/v1/admin/users?per_page=1000').users.find(x => x.email.toLowerCase() === e);
  const t = call('get', '/rest/v1/technicians?select=id,name,email,language&email=ilike.' + encodeURIComponent(e))[0];
  if (!u || !t) throw new Error('Utilisateur introuvable : ' + e);
  const pw = newPassword();
  call('put', '/auth/v1/admin/users/' + u.id, { password: pw });
  call('patch', '/rest/v1/technicians?id=eq.' + t.id, { must_change: true });
  mail(t, pw); Logger.log('Mot de passe réinitialisé : ' + e);
}
