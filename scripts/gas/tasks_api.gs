/**
 * Google Apps Script - TODO Tasks API (Sheets backend)
 *
 * Deploy as a web app (Execute the app as: Me, Who has access: Anyone with the link or your desired setting)
 *
 * Sheet: "Sheet1"
 * Columns (header row, exact order):
 * id | title | description | status | deadline | createdAt | updatedAt | isDeleted
 *
 * API:
 *  - GET: returns all tasks (exclude rows where isDeleted = true)
 *    Optional: ?id=<id> to fetch a single task
 *
 *  - POST: single endpoint with body JSON { action: 'CREATE'|'UPDATE'|'DELETE', ...payload }
 *    - CREATE: returns { success, message, id }
 *    - UPDATE: returns { success, message }
 *    - DELETE: returns { success, message }
 *
 * Responses are JSON via ContentService.
 */

/* ---------- Configuration ---------- */
// Resource configuration: keys used by the client (lowercase)
var RESOURCE_CONFIG = {
  tasks: {
    sheetName: 'Tasks',
    headers: ['id', 'title', 'description', 'status', 'deadline', 'createdAt', 'updatedAt', 'isDeleted']
  },
  expenses: {
    sheetName: 'Expenses',
    headers: ['id', 'title', 'amount', 'category', 'note', 'date', 'createdAt', 'updatedAt', 'isDeleted']
  },
  eedulu: {
    sheetName: 'Eedulu',
    headers: ['id', 'name', 'details', 'date', 'createdAt', 'updatedAt', 'isDeleted']
  }
};

// Default resource key
var DEFAULT_RESOURCE = 'tasks';

/* ---------- Entry points ---------- */
function doGet(e) {
  try {
    var resource = (e && e.parameter && (e.parameter.sheet || e.parameter.resource)) ? (e.parameter.sheet || e.parameter.resource).toString().toLowerCase() : DEFAULT_RESOURCE;
    var cfg = getResourceConfig(resource);
    var sheet = getSheetByName(cfg.sheetName);
    ensureHeaders(sheet, cfg.headers);

    // Optional single-id fetch via query string ?id=<id>
    if (e && e.parameter && e.parameter.id) {
      var id = e.parameter.id;
      var item = getObjectById(sheet, cfg.headers, id);
      if (!item) return jsonError('Not found', 404);
      return jsonSuccess(item);
    }

    var items = readAllObjects(sheet, cfg.headers);
    return jsonSuccess(items);
  } catch (err) {
    return jsonError('Server error: ' + toSafeString(err));
  }
}

function doPost(e) {
  try {
    if (!e || !e.postData || !e.postData.contents) return jsonError('Missing request body', 400);

    var body;
    try {
      body = JSON.parse(e.postData.contents);
    } catch (parseErr) {
      return jsonError('Invalid JSON body: ' + toSafeString(parseErr), 400);
    }

    var action = (body.action || '').toString().trim().toUpperCase();
    var resource = (body.sheet || body.resource || (e && e.parameter && (e.parameter.sheet || e.parameter.resource))) ? (body.sheet || body.resource || e.parameter.sheet || e.parameter.resource).toString().toLowerCase() : DEFAULT_RESOURCE;
    var cfg = getResourceConfig(resource);

    if (!action) return jsonError('Missing action', 400);

    var sheet = getSheetByName(cfg.sheetName);
    ensureHeaders(sheet, cfg.headers);

    switch (action) {
      case 'CREATE':
        return handleCreateGeneric(sheet, cfg.headers, body);
      case 'UPDATE':
        return handleUpdateGeneric(sheet, cfg.headers, body);
      case 'DELETE':
        return handleDeleteGeneric(sheet, cfg.headers, body);
      default:
        return jsonError('Invalid action', 400);
    }
  } catch (err) {
    return jsonError('Server error: ' + toSafeString(err));
  }
}

/* ---------- Handlers ---------- */

function handleCreate(sheet, body) {
  // Deprecated - keep for backwards compatibility
  return handleCreateGeneric(sheet, ['id','title','description','status','deadline','createdAt','updatedAt','isDeleted'], body);
}

function handleUpdate(sheet, body) {
  return handleUpdateGeneric(sheet, getHeaders(sheet), body);
}

function handleDelete(sheet, body) {
  return handleDeleteGeneric(sheet, getHeaders(sheet), body);
}

/* ---------- Generic handlers for any resource ---------- */

function handleCreateGeneric(sheet, headers, body) {
  var cfgHeaders = (Array.isArray(headers)) ? headers : headers;
  // Build object from body but only for known headers
  var obj = {};
  for (var i = 0; i < cfgHeaders.length; i++) {
    var key = cfgHeaders[i];
    if (key === 'id') continue;
    if (body[key] !== undefined) {
      obj[key] = (key.toLowerCase() === 'date' || key.toLowerCase() === 'deadline') ? normalizeDateInput(body[key]) : body[key];
    }
  }
  // Basic validation: require at least one meaningful field (title/name/amount)
  if (!obj.title && !obj.name && !obj.amount) return jsonError('Missing required fields', 400);

  var id = '' + Date.now();
  var now = new Date().toISOString();
  obj.id = id;
  obj.createdAt = now;
  obj.updatedAt = now;
  obj.isDeleted = false;

  appendRowFromObject(sheet, obj);
  return jsonSuccess({ id: id }, 'Created successfully');
}

function handleUpdateGeneric(sheet, headers, body) {
  var id = safeString(body.id);
  if (!id) return jsonError('Missing required field: id', 400);
  var rowIndex = findRowIndexByIdWithHeaders(sheet, headers, id);
  if (rowIndex < 0) return jsonError('Not found', 404);
  var rowObj = rowToObject(headers, getRowValues(sheet, rowIndex));
  var changed = false;
  for (var i = 0; i < headers.length; i++) {
    var key = headers[i];
    if (key === 'id' || key.toLowerCase() === 'createdat') continue;
    if (body[key] !== undefined) {
      rowObj[key] = (key.toLowerCase() === 'date' || key.toLowerCase() === 'deadline') ? normalizeDateInput(body[key]) : body[key];
      changed = true;
    }
  }
  if (!changed) return jsonError('No updatable fields provided', 400);
  rowObj.updatedAt = new Date().toISOString();
  setRowFromObject(sheet, rowIndex, headers, rowObj);
  return jsonSuccess(null, 'Updated successfully');
}

function handleDeleteGeneric(sheet, headers, body) {
  var id = safeString(body.id);
  if (!id) return jsonError('Missing required field: id', 400);
  var rowIndex = findRowIndexByIdWithHeaders(sheet, headers, id);
  if (rowIndex < 0) return jsonError('Not found', 404);
  var rowObj = rowToObject(headers, getRowValues(sheet, rowIndex));
  if (rowObj.isDeleted === true) return jsonSuccess(null, 'Already deleted');
  rowObj.isDeleted = true;
  rowObj.updatedAt = new Date().toISOString();
  setRowFromObject(sheet, rowIndex, headers, rowObj);
  return jsonSuccess(null, 'Deleted successfully');
}

/* ---------- Read / Write helpers ---------- */

function getSheet() {
  return getSheetByName(RESOURCE_CONFIG[DEFAULT_RESOURCE].sheetName);
}

function getResourceConfig(key) {
  key = (key || '').toString().toLowerCase();
  if (!RESOURCE_CONFIG[key]) key = DEFAULT_RESOURCE;
  return RESOURCE_CONFIG[key];
}

function getSheetByName(name) {
  var ss = SpreadsheetApp.getActiveSpreadsheet();
  if (!ss) throw new Error('No active spreadsheet available');
  var sheet = ss.getSheetByName(name);
  if (!sheet) {
    sheet = ss.insertSheet(name);
  }
  return sheet;
}

function ensureHeaders(sheet) {
  // deprecated old signature
  return ensureHeaders(sheet, null);
}

function ensureHeaders(sheet, headers) {
  headers = headers || RESOURCE_CONFIG[DEFAULT_RESOURCE].headers;
  var firstRow = sheet.getRange(1, 1, 1, Math.max(headers.length, sheet.getLastColumn())).getValues()[0] || [];
  var needWrite = false;
  if (firstRow.length < headers.length) needWrite = true;
  else {
    for (var i = 0; i < headers.length; i++) {
      if ((firstRow[i] || '').toString().trim().toLowerCase() !== headers[i].toLowerCase()) {
        needWrite = true;
        break;
      }
    }
  }
  if (needWrite) {
    sheet.getRange(1, 1, 1, headers.length).setValues([headers]);
    sheet.setFrozenRows(1);
  }

}

function getHeaders(sheet) {
  var headerRow = sheet.getRange(1, 1, 1, sheet.getLastColumn()).getValues()[0] || [];
  return headerRow.map(function (h) { return (h || '').toString().trim(); });
}

function readAllTasks(sheet) {
  var headers = getHeaders(sheet);
  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return [];
  var data = sheet.getRange(2, 1, lastRow - 1, headers.length).getValues();

  var tasks = [];
  for (var r = 0; r < data.length; r++) {
    var obj = rowToObject(headers, data[r]);
    // Normalize isDeleted boolean
    if (obj.isDeleted === true || obj.isDeleted === 'TRUE' || obj.isDeleted === 'true') {
      continue; // skip deleted rows
    }
    tasks.push(obj);
  }
  return tasks;
}

function getTaskById(sheet, id) {
  var rowIndex = findRowIndexById(sheet, id);
  if (rowIndex < 0) return null;
  var headers = getHeaders(sheet);
  var row = getRowValues(sheet, rowIndex);
  var obj = rowToObject(headers, row);
  if (obj.isDeleted === true || obj.isDeleted === 'TRUE' || obj.isDeleted === 'true') return null;
  return obj;
}

function findRowIndexById(sheet, id) {
  var headers = getHeaders(sheet);
  var idCol = headers.map(function (h) { return h.toLowerCase(); }).indexOf('id');
  if (idCol < 0) return -1;

  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return -1;
  var data = sheet.getRange(2, idCol + 1, lastRow - 1, 1).getValues();
  for (var i = 0; i < data.length; i++) {
    var cell = data[i][0];
    if (cell === id || (cell !== null && cell !== undefined && cell.toString() === id)) {
      return i + 2; // sheet row number
    }
  }
  return -1;
}

function findRowIndexByIdWithHeaders(sheet, headers, id) {
  var idCol = headers.map(function (h) { return h.toLowerCase(); }).indexOf('id');
  if (idCol < 0) return -1;
  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return -1;
  var data = sheet.getRange(2, idCol + 1, lastRow - 1, 1).getValues();
  for (var i = 0; i < data.length; i++) {
    var cell = data[i][0];
    if (cell === id || (cell !== null && cell !== undefined && cell.toString() === id)) {
      return i + 2;
    }
  }
  return -1;
}

function getObjectById(sheet, headers, id) {
  var idx = findRowIndexByIdWithHeaders(sheet, headers, id);
  if (idx < 0) return null;
  return rowToObject(headers, getRowValues(sheet, idx));
}

function readAllObjects(sheet, headers) {
  var lastRow = sheet.getLastRow();
  if (lastRow < 2) return [];
  var data = sheet.getRange(2, 1, lastRow - 1, headers.length).getValues();
  var items = [];
  for (var r = 0; r < data.length; r++) {
    var obj = rowToObject(headers, data[r]);
    if (obj.isDeleted === true || obj.isDeleted === 'TRUE' || obj.isDeleted === 'true') continue;
    items.push(obj);
  }
  return items;
}

function getRowValues(sheet, rowNumber) {
  var headers = getHeaders(sheet);
  return sheet.getRange(rowNumber, 1, 1, headers.length).getValues()[0];
}

function appendRowFromObject(sheet, obj) {
  var headers = getHeaders(sheet);
  var row = headers.map(function (h) {
    var key = h;
    var v = obj[key];
    // store booleans/raw values directly; allow Sheets to format
    if (v === undefined) return '';
    return v;
  });
  sheet.appendRow(row);
}

function setRowFromObject(sheet, rowNumber, headers, obj) {
  var row = headers.map(function (h) {
    var key = h;
    var v = obj[key];
    if (v === undefined) return '';
    return v;
  });
  sheet.getRange(rowNumber, 1, 1, headers.length).setValues([row]);
}

function rowToObject(headers, row) {
  var obj = {};
  for (var i = 0; i < headers.length; i++) {
    var key = headers[i];
    var val = row[i];

    // Normalize dates to ISO when they're Date objects
    if (val instanceof Date) {
      obj[key] = val.toISOString();
    } else if (val === '' || val === null || val === undefined) {
      obj[key] = (key.toLowerCase() === 'isdeleted') ? false : '';
    } else {
      obj[key] = val;
      // Convert "TRUE"/"FALSE" strings to booleans for isDeleted
      if (key.toLowerCase() === 'isdeleted') {
        if (typeof val === 'string') {
          var low = val.toLowerCase();
          obj[key] = (low === 'true' || low === 't' || low === '1');
        } else {
          obj[key] = !!val;
        }
      }
    }
  }
  return obj;
}

/* ---------- Utilities ---------- */

function normalizeDateInput(input) {
  if (input === null || input === undefined || input === '') return '';
  // Accept Date object, timestamp, or ISO/string
  if (input instanceof Date) return input.toISOString();
  // numeric => treat as ms timestamp
  if (!isNaN(input) && (typeof input === 'number' || /^\d+$/.test(input))) {
    try { return new Date(Number(input)).toISOString(); } catch (e) { /* fallthrough */ }
  }
  // attempt Date parse
  var parsed = Date.parse(input);
  if (!isNaN(parsed)) return new Date(parsed).toISOString();
  // fallback to raw string
  return input.toString();
}

function safeString(v) {
  return (v === undefined || v === null) ? '' : v.toString();
}

function toSafeString(err) {
  try { return (err && err.toString) ? err.toString() : String(err); } catch (e) { return 'Unknown error'; }
}

/* ---------- Response formatters ---------- */

function jsonSuccess(data, message) {
  var payload = { success: true };
  if (message) payload.message = message;
  if (data !== undefined && data !== null) payload.data = data;
  return ContentService.createTextOutput(JSON.stringify(payload)).setMimeType(ContentService.MimeType.JSON);
}

function jsonError(message, status) {
  var payload = { success: false, message: message || 'Error' };
  if (status) payload.status = status;
  return ContentService.createTextOutput(JSON.stringify(payload)).setMimeType(ContentService.MimeType.JSON);
}

/* ---------- Helpers ---------- */

// Get a single task object by id (string) - returns object or null
// (Wrapper to expose same behavior as readAllTasks but single row)
function getTaskObjectById(id) {
  var sheet = getSheet();
  return getTaskById(sheet, id);
}
