@IsTest
private class EquipmentRestResourceTest {
  private static Equipment__c seed() {
    Equipment__c eq = new Equipment__c(
      Name = 'Excavadora 1',
      Category__c = 'Maquinaria Pesada',
      Status__c = 'Disponible',
      Brand__c = 'CAT'
    );
    insert eq;
    insert new Equipment__c(
      Name = 'Generador 1',
      Category__c = 'Generador',
      Status__c = 'En Alquiler'
    );
    return eq;
  }

  private static RestResponse call(String uri, Map<String, String> params) {
    RestRequest req = new RestRequest();
    req.requestURI = uri;
    req.httpMethod = 'GET';
    if (params != null) {
      req.params.putAll(params);
    }
    RestContext.request = req;
    RestContext.response = new RestResponse();
    EquipmentRestResource.doGet();
    return RestContext.response;
  }

  @IsTest
  static void listsAllEquipment() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      seed();
      RestResponse res = call('/services/apexrest/mineops/v1/equipment', null);
      List<Object> body = (List<Object>) JSON.deserializeUntyped(
        res.responseBody.toString()
      );
      Assert.areEqual(2, body.size());
    }
  }

  @IsTest
  static void filtersByStatus() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      seed();
      RestResponse res = call(
        '/services/apexrest/mineops/v1/equipment',
        new Map<String, String>{ 'status' => 'En Alquiler' }
      );
      List<Object> body = (List<Object>) JSON.deserializeUntyped(
        res.responseBody.toString()
      );
      Assert.areEqual(1, body.size());
    }
  }

  @IsTest
  static void returnsOneById() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      Equipment__c eq = seed();
      RestResponse res = call(
        '/services/apexrest/mineops/v1/equipment/' + eq.Id,
        null
      );
      Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(
        res.responseBody.toString()
      );
      Assert.areEqual('Excavadora 1', body.get('name'));
      Assert.areEqual('CAT', body.get('brand'));
    }
  }

  @IsTest
  static void returns404ForUnknownId() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      Equipment__c eq = seed();
      Id gone = eq.Id;
      delete eq;
      RestResponse res = call(
        '/services/apexrest/mineops/v1/equipment/' + gone,
        null
      );
      Assert.areEqual(404, res.statusCode);
    }
  }

  @IsTest
  static void returns400ForInvalidId() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      RestResponse res = call('/services/apexrest/mineops/v1/equipment/xyz', null);
      Assert.areEqual(400, res.statusCode);
    }
  }
}
