public without sharing class BillingController {

    @AuraEnabled(cacheable=true)
    public static List<Service__c> getServices() {
        return [
            SELECT Id, Name, Price__c, Category__c
            FROM Service__c
            ORDER BY Name ASC
        ];
    }

    @AuraEnabled
    public static Id getOrCreateBill(Id appointmentId) {
        List<Bill__c> existing = [
            SELECT Id FROM Bill__c
            WHERE Appointment__c = :appointmentId
            LIMIT 1
        ];
        if (!existing.isEmpty()) return existing[0].Id;

        Bill__c bill = new Bill__c(
            Appointment__c = appointmentId,
            Total_Amount__c = 0,
            Amount_Paid__c = 0,
            Status__c = 'Unpaid'
        );
        insert bill;
        return bill.Id;
    }

    @AuraEnabled
    public static void addServices(Id appointmentId, List<ServiceWrapper> services) {
        if (appointmentId == null || services == null || services.isEmpty()) return;

        List<Bill__c> existingBills = [
            SELECT Id FROM Bill__c
            WHERE Appointment__c = :appointmentId
            LIMIT 1
        ];

        Bill__c bill;
        if (existingBills.isEmpty()) {
            bill = new Bill__c(
                Appointment__c = appointmentId,
                Total_Amount__c = 0,
                Amount_Paid__c = 0,
                Status__c = 'Unpaid'
            );
            insert bill;
        } else {
            bill = existingBills[0];
        }

        List<Bill_Line_Item__c> itemsToInsert = new List<Bill_Line_Item__c>();
        for (ServiceWrapper sw : services) {
            if (sw.serviceId == null || sw.quantity == null || sw.quantity <= 0) continue;
            itemsToInsert.add(new Bill_Line_Item__c(
                Appointment__c = appointmentId,
                Service__c = sw.serviceId,
                Quantity__c = sw.quantity,
                Bill__c = bill.Id
            ));
        }

        if (!itemsToInsert.isEmpty()) {
            insert itemsToInsert;
        }
    }

    public class ServiceWrapper {
        @AuraEnabled public Id serviceId;
        @AuraEnabled public Integer quantity;
        @AuraEnabled public Decimal price;
    }
}