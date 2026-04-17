trigger BillLineItemTrigger on Bill_Line_Item__c (
    before insert,
    before update,
    after insert,
    after update,
    after delete,
    after undelete
) {
    BillLineItemTriggerHandler.handle(
        Trigger.new,
        Trigger.old,
        Trigger.operationType
    );
}