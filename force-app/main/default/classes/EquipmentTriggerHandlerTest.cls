@IsTest
private class EquipmentTriggerHandlerTest {
  @IsTest
  static void createsInspectionWhenStatusBecomesRented() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      Equipment__c eq = new Equipment__c(
        Name = 'Grúa 1',
        Category__c = 'Maquinaria Pesada',
        Status__c = 'Disponible'
      );
      insert eq;

      eq.Status__c = 'En Alquiler';
      Test.startTest();
      update eq;
      Test.stopTest();

      List<Inspection__c> result = [
        SELECT Inspection_Date__c
        FROM Inspection__c
        WHERE Equipment__c = :eq.Id
      ];
      Assert.areEqual(1, result.size(), 'Debe crear una inspección');
      Assert.areEqual(Date.today(), result[0].Inspection_Date__c);
    }
  }

  @IsTest
  static void ignoresOtherStatusChangesAndRepeatedUpdates() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      Equipment__c eq = new Equipment__c(
        Name = 'Grúa 2',
        Category__c = 'Maquinaria Pesada',
        Status__c = 'Disponible'
      );
      insert eq;

      eq.Status__c = 'En Mantenimiento';
      update eq;
      Assert.areEqual(0, [SELECT COUNT() FROM Inspection__c], 'Sin inspección');

      eq.Status__c = 'En Alquiler';
      update eq;
      eq.Brand__c = 'CAT';
      update eq; // sigue "En Alquiler": no debe duplicar
      Assert.areEqual(1, [SELECT COUNT() FROM Inspection__c]);
    }
  }

  @IsTest
  static void handlesBulkUpdates() {
    System.runAs(MineOpsTestUtils.createInternalUser('mtest')) {
      List<Equipment__c> items = new List<Equipment__c>();
      for (Integer i = 0; i < 200; i++) {
        items.add(
          new Equipment__c(Name = 'Equipo ' + i, Category__c = 'Maquinaria Pesada',
        Status__c = 'Disponible')
        );
    }
    insert items;
    for (Equipment__c eq : items) {
      eq.Status__c = 'En Alquiler';
    }
    update items;
    Assert.areEqual(200, [SELECT COUNT() FROM Inspection__c]);
    }
  }

  @IsTest
  static void blocksStatusChangeWhenUserCannotCreateInspections() {
    // Usuario con edición de Equipment__c pero SIN crear Inspection__c.
    User limited = MineOpsTestUtils.createUserWithoutPermissionSet('mlimit');
    PermissionSet ps = new PermissionSet(
      Name = 'Tmp_Equipment_Only',
      Label = 'Tmp Equipment Only'
    );
    insert ps;
    insert new List<ObjectPermissions>{
      new ObjectPermissions(
        ParentId = ps.Id,
        SobjectType = 'Equipment__c',
        PermissionsCreate = true,
        PermissionsRead = true,
        PermissionsEdit = true
      ),
      new ObjectPermissions(
        ParentId = ps.Id,
        SobjectType = 'Inspection__c',
        PermissionsRead = true
      )
    };
    insert new List<FieldPermissions>{
      new FieldPermissions(
        ParentId = ps.Id,
        SobjectType = 'Equipment__c',
        Field = 'Equipment__c.Status__c',
        PermissionsRead = true,
        PermissionsEdit = true
      )
    };
    insert new PermissionSetAssignment(
      AssigneeId = limited.Id,
      PermissionSetId = ps.Id
    );

    System.runAs(limited) {
      Equipment__c eq = new Equipment__c(
        Name = 'Grúa 3',
        Category__c = 'Maquinaria Pesada',
        Status__c = 'Disponible'
      );
      insert eq;
      eq.Status__c = 'En Alquiler';
      try {
        update eq;
        Assert.fail('Debe bloquearse sin permiso de crear Inspection__c');
      } catch (DmlException e) {
        Assert.isTrue(
          e.getMessage().containsIgnoreCase('Inspection'),
          'Mensaje inesperado: ' + e.getMessage()
        );
      }
    }
  }
}
