public without sharing class BillLineItemTriggerHandler {

    public static void handle(
        List<Bill_Line_Item__c> newList,
        List<Bill_Line_Item__c> oldList,
        System.TriggerOperation operationType
    ) {
        switch on operationType {
            when BEFORE_INSERT {
                BillLineItemService.onBeforeInsert(newList);
            }
            when BEFORE_UPDATE {
                BillLineItemService.onBeforeUpdate(newList);
            }
            when AFTER_INSERT {
                BillLineItemService.onAfterInsert(newList);
            }
            when AFTER_UPDATE {
                BillLineItemService.onAfterUpdate(newList, oldList);
            }
            when AFTER_DELETE {
                BillLineItemService.onAfterDelete(oldList);
            }
            when AFTER_UNDELETE {
                BillLineItemService.onAfterUndelete(newList);
            }
        }
    }
}