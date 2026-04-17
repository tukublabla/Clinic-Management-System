public without sharing class BillLineItemService {

    public static void onBeforeInsert(List<Bill_Line_Item__c> newList) {
        System.debug('=== onBeforeInsert fired. Records: ' + newList.size());
        setUnitPriceAndName(newList);
        assignBill(newList);
    }

    public static void onBeforeUpdate(List<Bill_Line_Item__c> newList) {
        setUnitPriceAndName(newList);
    }

    public static void onAfterInsert(List<Bill_Line_Item__c> newList) {
        System.debug('=== onAfterInsert fired. Records: ' + newList.size());
        recalculateBillTotal(newList, null);
    }

    public static void onAfterUpdate(
        List<Bill_Line_Item__c> newList,
        List<Bill_Line_Item__c> oldList
    ) {
        recalculateBillTotal(newList, oldList);
    }

    public static void onAfterDelete(List<Bill_Line_Item__c> oldList) {
        recalculateBillTotal(null, oldList);
    }

    public static void onAfterUndelete(List<Bill_Line_Item__c> newList) {
        recalculateBillTotal(newList, null);
    }

    private static void setUnitPriceAndName(List<Bill_Line_Item__c> newList) {
        System.debug('=== setUnitPriceAndName fired');
        Set<Id> serviceIds = new Set<Id>();
        for (Bill_Line_Item__c item : newList) {
            System.debug('Item Service__c: ' + item.Service__c);
            System.debug('Item Appointment__c: ' + item.Appointment__c);
            if (item.Service__c != null) {
                serviceIds.add(item.Service__c);
            }
        }

        System.debug('Service IDs collected: ' + serviceIds);
        if (serviceIds.isEmpty()) {
            System.debug('=== serviceIds is EMPTY - returning early');
            return;
        }

        Map<Id, Service__c> serviceMap = new Map<Id, Service__c>([
            SELECT Id, Name, Price__c
            FROM Service__c
            WHERE Id IN :serviceIds
        ]);

        System.debug('Services found in DB: ' + serviceMap.size());

        for (Bill_Line_Item__c item : newList) {
            if (item.Service__c != null && serviceMap.containsKey(item.Service__c)) {
                Service__c svc = serviceMap.get(item.Service__c);
                item.Unit_Price__c = svc.Price__c;
                item.Name = svc.Name;
                System.debug('Set price: ' + svc.Price__c + ' and name: ' + svc.Name);
            }
        }
    }

    private static void assignBill(List<Bill_Line_Item__c> newList) {
        System.debug('=== assignBill fired');
        Set<Id> appointmentIds = new Set<Id>();
        for (Bill_Line_Item__c item : newList) {
            if (item.Appointment__c != null) {
                appointmentIds.add(item.Appointment__c);
            }
        }

        System.debug('Appointment IDs: ' + appointmentIds);
        if (appointmentIds.isEmpty()) {
            System.debug('=== appointmentIds is EMPTY - returning early');
            return;
        }

        Map<Id, Id> appointmentToBillId = new Map<Id, Id>();
        for (Bill__c bill : [
            SELECT Id, Appointment__c
            FROM Bill__c
            WHERE Appointment__c IN :appointmentIds
        ]) {
            appointmentToBillId.put(bill.Appointment__c, bill.Id);
        }

        System.debug('Existing Bills found: ' + appointmentToBillId.size());

        Set<Id> appointmentsNeedingBill = new Set<Id>();
        for (Bill_Line_Item__c item : newList) {
            if (item.Appointment__c != null
                && !appointmentToBillId.containsKey(item.Appointment__c)) {
                appointmentsNeedingBill.add(item.Appointment__c);
            }
        }

        System.debug('Appointments needing Bill: ' + appointmentsNeedingBill.size());

        if (!appointmentsNeedingBill.isEmpty()) {
            List<Bill__c> billsToCreate = new List<Bill__c>();
            for (Id apptId : appointmentsNeedingBill) {
                billsToCreate.add(new Bill__c(
                    Appointment__c = apptId,
                    Total_Amount__c = 0,
                    Amount_Paid__c = 0,
                    Status__c = 'Unpaid'
                ));
            }

            System.debug('Creating Bills: ' + billsToCreate.size());
            insert billsToCreate;
            System.debug('Bills created successfully');

            for (Bill__c bill : billsToCreate) {
                appointmentToBillId.put(bill.Appointment__c, bill.Id);
            }
        }

        for (Bill_Line_Item__c item : newList) {
            if (item.Appointment__c != null
                && appointmentToBillId.containsKey(item.Appointment__c)) {
                item.Bill__c = appointmentToBillId.get(item.Appointment__c);
                System.debug('Linked Bill: ' + item.Bill__c + ' to item');
            }
        }
    }

    private static void recalculateBillTotal(
        List<Bill_Line_Item__c> newList,
        List<Bill_Line_Item__c> oldList
    ) {
        System.debug('=== recalculateBillTotal fired');
        Set<Id> billIds = new Set<Id>();

        if (newList != null) {
            for (Bill_Line_Item__c item : newList) {
                if (item.Bill__c != null) billIds.add(item.Bill__c);
            }
        }
        if (oldList != null) {
            for (Bill_Line_Item__c item : oldList) {
                if (item.Bill__c != null) billIds.add(item.Bill__c);
            }
        }

        System.debug('Bill IDs to recalculate: ' + billIds);
        if (billIds.isEmpty()) {
            System.debug('=== billIds EMPTY - returning early');
            return;
        }

        Map<Id, Decimal> billTotals = new Map<Id, Decimal>();
        for (Id billId : billIds) {
            billTotals.put(billId, 0);
        }

        for (Bill_Line_Item__c item : [
            SELECT Bill__c, Line_Total__c
            FROM Bill_Line_Item__c
            WHERE Bill__c IN :billIds
            AND Line_Total__c != null
        ]) {
            billTotals.put(item.Bill__c, billTotals.get(item.Bill__c) + item.Line_Total__c);
        }

        List<Bill__c> billsToUpdate = new List<Bill__c>();
        for (Id billId : billTotals.keySet()) {
            billsToUpdate.add(new Bill__c(
                Id = billId,
                Total_Amount__c = billTotals.get(billId)
            ));
        }

        System.debug('Bills to update: ' + billsToUpdate.size());
        if (!billsToUpdate.isEmpty()) {
            update billsToUpdate;
            System.debug('Bills updated successfully');
        }
    }
}