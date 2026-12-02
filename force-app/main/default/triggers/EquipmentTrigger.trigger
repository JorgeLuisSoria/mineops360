/**
 * Trigger de Equipment__c. Sin lógica: delega todo en EquipmentTriggerHandler.
 */
trigger EquipmentTrigger on Equipment__c(after update) {
  EquipmentTriggerHandler.afterUpdate(Trigger.new, Trigger.oldMap);
}
