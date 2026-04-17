public without sharing class PaymentController {

    @AuraEnabled
    public static BillWrapper searchBillByAppointment(String appointmentName) {
        
        // Search Appointment by Name
        List<Appointment__c> appointments = [
            SELECT Id, Name
            FROM Appointment__c   
            WHERE Name = :appointmentName
            LIMIT 1
        ];

        if (appointments.isEmpty()) return null;

        Id appointmentId = appointments[0].Id;

        // Find Bill for this Appointment
        List<Bill__c> bills = [
            SELECT Id, Name, Total_Amount__c, Amount_Paid__c, 
                   Balance_Due__c, Status__c
            FROM Bill__c
            WHERE Appointment__c = :appointmentId
            LIMIT 1
        ];

        if (bills.isEmpty()) return null;

        Bill__c bill = bills[0];

        // Get Line Items
        List<Bill_Line_Item__c> lineItems = [
            SELECT Id, Name, Unit_Price__c, Quantity__c, 
                   Line_Total__c, Is_Paid__c, Service__c
            FROM Bill_Line_Item__c
            WHERE Bill__c = :bill.Id
        ];

        // Build Wrapper
        BillWrapper wrapper = new BillWrapper();
        wrapper.billId = bill.Id;
        wrapper.billName = bill.Name;
        wrapper.totalAmount = bill.Total_Amount__c;
        wrapper.amountPaid = bill.Amount_Paid__c;
        wrapper.balanceDue = bill.Balance_Due__c;
        wrapper.status = bill.Status__c;
        wrapper.lineItems = lineItems;

        return wrapper;
    }

    @AuraEnabled
public static void collectPayment(List<Id> lineItemIds) {
    if (lineItemIds == null || lineItemIds.isEmpty()) return;

    // Mark selected line items as paid
    List<Bill_Line_Item__c> itemsToUpdate = new List<Bill_Line_Item__c>();
    for (Id itemId : lineItemIds) {
        itemsToUpdate.add(new Bill_Line_Item__c(
            Id = itemId,
            Is_Paid__c = true
        ));
    }
    update itemsToUpdate;

    // Get Bill ID from first line item
    List<Bill_Line_Item__c> firstItems = [
        SELECT Bill__c 
        FROM Bill_Line_Item__c
        WHERE Id = :lineItemIds[0]
        LIMIT 1
    ];

    if (firstItems.isEmpty()) return;
    Id billId = firstItems[0].Bill__c;

    if (billId == null) return;

    // Check all line items for this bill
    List<Bill_Line_Item__c> allItems = [
        SELECT Id, Is_Paid__c, Line_Total__c, Quantity__c, Unit_Price__c
        FROM Bill_Line_Item__c
        WHERE Bill__c = :billId
    ];

    Integer totalItems = allItems.size();
    Integer paidItems = 0;
    Decimal amountPaid = 0;

    for (Bill_Line_Item__c item : allItems) {
        if (item.Is_Paid__c) {
            paidItems++;
            Decimal lineTotal = 0;
            if (item.Line_Total__c != null) {
                lineTotal = item.Line_Total__c;
            } else if (item.Quantity__c != null && item.Unit_Price__c != null) {
                lineTotal = item.Quantity__c * item.Unit_Price__c;
            }
            amountPaid += lineTotal;
        }
    }

    // Determine Bill Status
    String newStatus;
    if (paidItems == 0) {
        newStatus = 'Unpaid';
    } else if (paidItems == totalItems) {
        newStatus = 'Paid';
    } else {
        newStatus = 'Partially Paid';
    }

    update new Bill__c(
        Id = billId,
        Amount_Paid__c = amountPaid,
        Status__c = newStatus
    );
}

    public class BillWrapper {
        @AuraEnabled public Id billId;
        @AuraEnabled public String billName;
        @AuraEnabled public Decimal totalAmount;
        @AuraEnabled public Decimal amountPaid;
        @AuraEnabled public Decimal balanceDue;
        @AuraEnabled public String status;
        @AuraEnabled public List<Bill_Line_Item__c> lineItems;
    }
}