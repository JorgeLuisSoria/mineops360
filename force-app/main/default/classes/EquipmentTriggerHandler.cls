/**
 * Lógica de negocio del trigger de Equipment__c.
 * Regla: cuando un equipo pasa a "En Alquiler" se crea una Inspection__c
 * pendiente (inspección de entrega) para que el técnico la complete.
 *
 * Bulkificado: una sola DML sin importar cuántos equipos cambien.
 * El insert corre en modo usuario: quien cambia el estado debe tener permiso
 * de crear Inspection__c (se concede en los permission sets de los roles que
 * pueden alquilar). Si no lo tiene, el cambio de estado se bloquea.
 */
public with sharing class EquipmentTriggerHandler {
  @TestVisible
  private static final String STATUS_RENTED = 'En Alquiler';

  public static void afterUpdate(
    List<Equipment__c> newRecords,
    Map<Id, Equipment__c> oldMap
  ) {
    List<Inspection__c> inspections = new List<Inspection__c>();
    for (Equipment__c eq : newRecords) {
      Equipment__c before = oldMap.get(eq.Id);
      if (eq.Status__c == STATUS_RENTED && before.Status__c != STATUS_RENTED) {
        inspections.add(
          new Inspection__c(
            Equipment__c = eq.Id,
            Inspection_Date__c = Date.today()
          )
        );
      }
    }
    if (!inspections.isEmpty()) {
      insert as user inspections;
    }
  }
}
