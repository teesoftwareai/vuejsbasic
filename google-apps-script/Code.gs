/**
 * WebCraft CMS - Google Apps Script Drive Upload API
 * Keep this script in the SAME Apps Script project as the supplied /exec URL,
 * then Deploy > Manage deployments > Edit > New version.
 *
 * Script Properties required:
 *   DRIVE_FOLDER_ID = 1w0qIhN_TRPHRPMetsIXSmYBPnWA5Ib-P
 *   SUPABASE_URL = https://YOUR_PROJECT.supabase.co
 *   SUPABASE_PUBLISHABLE_KEY = sb_publishable_...
 *
 * The client sends the logged-in Supabase access token. This script validates
 * it against Supabase Auth before writing a file to Drive.
 */
const MAX_FILE_BYTES = 5 * 1024 * 1024;
const ALLOWED_TYPES = ['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/svg+xml'];

function doGet() {
  return json_({ success: true, service: 'WebCraft Drive API', version: '1.1.0' });
}

function doPost(e) {
  try {
    const body = JSON.parse((e && e.postData && e.postData.contents) || '{}');
    if (body.action !== 'upload') throw new Error('Unsupported action');
    const user = validateSupabaseToken_(body.accessToken);
    const mimeType = String(body.mimeType || '').toLowerCase();
    if (ALLOWED_TYPES.indexOf(mimeType) === -1) throw new Error('Unsupported image type');
    if (!body.base64 || !body.fileName) throw new Error('Missing file data');
    const bytes = Utilities.base64Decode(body.base64);
    if (bytes.length > MAX_FILE_BYTES) throw new Error('File exceeds 5 MB limit');

    const props = PropertiesService.getScriptProperties();
    const folderId = props.getProperty('DRIVE_FOLDER_ID');
    if (!folderId) throw new Error('DRIVE_FOLDER_ID is not configured');
    const folder = DriveApp.getFolderById(folderId);
    const safeName = String(body.fileName).replace(/[\\/:*?"<>|]/g, '_').slice(0, 120);
    const blob = Utilities.newBlob(bytes, mimeType, safeName);
    const file = folder.createFile(blob);
    file.setSharing(DriveApp.Access.ANYONE_WITH_LINK, DriveApp.Permission.VIEW);
    const fileId = file.getId();
    // Use Google's lh5 image host so the returned URL can be embedded directly.
    const imageUrl = 'https://lh5.googleusercontent.com/d/' + fileId;
    return json_({
      success: true,
      id: fileId,
      name: file.getName(),
      url: imageUrl,
      imageUrl: imageUrl,
      driveUrl: file.getUrl(),
      owner: user.id
    });
  } catch (err) {
    return json_({ success: false, error: err.message || String(err) });
  }
}

function validateSupabaseToken_(accessToken) {
  if (!accessToken) throw new Error('Authentication required');
  const props = PropertiesService.getScriptProperties();
  const baseUrl = props.getProperty('SUPABASE_URL');
  const publishableKey = props.getProperty('SUPABASE_PUBLISHABLE_KEY');
  if (!baseUrl || !publishableKey) throw new Error('Supabase Script Properties are not configured');
  const response = UrlFetchApp.fetch(baseUrl.replace(/\\/$/, '') + '/auth/v1/user', {
    method: 'get',
    headers: { apikey: publishableKey, Authorization: 'Bearer ' + accessToken },
    muteHttpExceptions: true
  });
  if (response.getResponseCode() !== 200) throw new Error('Invalid or expired login session');
  return JSON.parse(response.getContentText());
}

function json_(data) {
  return ContentService.createTextOutput(JSON.stringify(data))
    .setMimeType(ContentService.MimeType.JSON);
}
