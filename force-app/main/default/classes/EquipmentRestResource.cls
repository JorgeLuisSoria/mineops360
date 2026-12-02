/**
 * API REST de equipos para sistemas externos.
 *   GET /services/apexrest/mineops/v1/equipment            -> lista (filtro opcional ?status=)
 *   GET /services/apexrest/mineops/v1/equipment/{id}       -> detalle
 * Respeta sharing, CRUD y FLS del usuario de integración (USER_MODE).
 */
@RestResource(urlMapping='/mineops/v1/equipment/*')
global with sharing class EquipmentRestResource {
  private static final Integer MAX_ROWS = 200;

  global class EquipmentDto {
    public Id id;
    public String name;
    public String category;
    public String brand;
    public String status;
    public String serialNumber;
    public String location;
    public String accountName;

    EquipmentDto(Equipment__c e) {
      id = e.Id;
      name = e.Name;
      category = e.Category__c;
      brand = e.Brand__c;
      status = e.Status__c;
      serialNumber = e.Serial_Number__c;
      location = e.Location__c;
      accountName = e.Account__r?.Name;
    }
  }

  @HttpGet
  global static void doGet() {
    RestRequest req = RestContext.request;
    RestResponse res = RestContext.response;
    res.addHeader('Content-Type', 'application/json');

    String last = req.requestURI.substringAfterLast('/');
    try {
      if (String.isNotBlank(last) && last != 'equipment') {
        respondOne(res, last);
      } else {
        respondList(res, req.params.get('status'));
      }
    } catch (QueryException e) {
      // Sin permisos de lectura (USER_MODE) o consulta inválida.
      writeError(res, 403, 'Acceso denegado o consulta inválida');
    }
  }

  private static void respondOne(RestResponse res, String recordId) {
    if (!(recordId instanceof Id)) {
      writeError(res, 400, 'Id inválido');
      return;
    }
    List<Equipment__c> found = [
      SELECT
        Id,
        Name,
        Category__c,
        Brand__c,
        Status__c,
        Serial_Number__c,
        Location__c,
        Account__r.Name
      FROM Equipment__c
      WHERE Id = :recordId
      WITH USER_MODE
    ];
    if (found.isEmpty()) {
      writeError(res, 404, 'Equipo no encontrado');
      return;
    }
    res.responseBody = Blob.valueOf(JSON.serialize(new EquipmentDto(found[0])));
  }

  private static void respondList(RestResponse res, String status) {
    List<Equipment__c> rows;
    if (String.isBlank(status)) {
      rows = [
        SELECT Id, Name, Category__c, Brand__c, Status__c, Serial_Number__c, Location__c, Account__r.Name
        FROM Equipment__c
        WITH USER_MODE
        ORDER BY Name
        LIMIT :MAX_ROWS
      ];
    } else {
      rows = [
        SELECT Id, Name, Category__c, Brand__c, Status__c, Serial_Number__c, Location__c, Account__r.Name
        FROM Equipment__c
        WHERE Status__c = :status
        WITH USER_MODE
        ORDER BY Name
        LIMIT :MAX_ROWS
      ];
    }
    List<EquipmentDto> out = new List<EquipmentDto>();
    for (Equipment__c e : rows) {
      out.add(new EquipmentDto(e));
    }
    res.responseBody = Blob.valueOf(JSON.serialize(out));
  }

  private static void writeError(RestResponse res, Integer code, String msg) {
    res.statusCode = code;
    res.responseBody = Blob.valueOf(
      JSON.serialize(new Map<String, String>{ 'error' => msg })
    );
  }
}
