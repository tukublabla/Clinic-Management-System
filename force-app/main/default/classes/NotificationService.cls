public class NotificationService {

    // Get Custom Notification Type Id
    private static Id getNotificationTypeId(String devName) {
        CustomNotificationType notifType = [
            SELECT Id
            FROM CustomNotificationType
            WHERE DeveloperName = :devName
            LIMIT 1
        ];
        return notifType.Id;
    }

    // ─── 1. Patient Registered Email ─────────────────────────────
    public static void sendPatientRegistrationEmail(List<Patient__c> newPatients) {
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Patient__c patient : newPatients) {
            if (patient.Email__c == null) continue;

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{ patient.Email__c });
            email.setSubject('Welcome to Our Clinic!');
            email.setHtmlBody(
                '<p>Dear ' + patient.Name + ',</p>' +
                '<p>Thank you for registering with our clinic. We are glad to have you with us.</p>' +
                '<p>If you have any questions, feel free to contact us.</p>' +
                '<br/>' +
                '<p>Best Regards,</p>' +
                '<p>Clinic Management Team</p>'
            );
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }

    // ─── 2. Appointment Booked — Email to Patient ─────────────────
    public static void sendAppointmentBookedEmail(List<Appointment__c> newAppointments) {
        Set<Id> patientIds = new Set<Id>();
        for (Appointment__c appt : newAppointments) {
            if (appt.Patient_Name__c != null) patientIds.add(appt.Patient_Name__c);
        }
        if (patientIds.isEmpty()) return;

        Map<Id, Patient__c> patientMap = new Map<Id, Patient__c>([
            SELECT Id, Name, Email__c
            FROM Patient__c
            WHERE Id IN :patientIds
        ]);

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Appointment__c appt : newAppointments) {
            if (appt.Patient_Name__c == null) continue;
            Patient__c patient = patientMap.get(appt.Patient_Name__c);
            if (patient == null || patient.Email__c == null) continue;

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{ patient.Email__c });
            email.setSubject('Appointment Booked — ' + appt.Name);
            email.setHtmlBody(
                '<p>Dear ' + patient.Name + ',</p>' +
                '<p>Your appointment has been successfully booked.</p>' +
                '<p><strong>Appointment ID:</strong> ' + appt.Name + '</p>' +
                '<p><strong>Date & Time:</strong> ' + appt.Appointment_Date_Time__c + '</p>' +
                '<p>Please arrive on time.</p>' +
                '<br/>' +
                '<p>Best Regards,</p>' +
                '<p>Clinic Management Team</p>'
            );
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }

    // ─── 3. Appointment Booked — Bell to Doctor ───────────────────
    public static void sendAppointmentBookedBellToDoctor(List<Appointment__c> newAppointments) {
        Set<Id> doctorIds = new Set<Id>();
        for (Appointment__c appt : newAppointments) {
            if (appt.Doctor__c != null) doctorIds.add(appt.Doctor__c);
        }
        if (doctorIds.isEmpty()) return;

        Map<Id, Doctor__c> doctorMap = new Map<Id, Doctor__c>([
            SELECT Id, Name, User__c
            FROM Doctor__c
            WHERE Id IN :doctorIds
        ]);

        Id notifTypeId = getNotificationTypeId('Doctor_Appointment_Notification');

        for (Appointment__c appt : newAppointments) {
            if (appt.Doctor__c == null) continue;
            Doctor__c doctor = doctorMap.get(appt.Doctor__c);
            if (doctor == null || doctor.User__c == null) continue;

            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('New Appointment Booked');
            notification.setBody('Patient appointment ' + appt.Name + ' has been booked for ' + appt.Appointment_Date_Time__c);
            notification.setNotificationTypeId(notifTypeId);
            notification.setTargetId(appt.Id);
            notification.send(new Set<String>{ doctor.User__c });
        }
    }

    // ─── 4. Appointment Completed — Email to Patient ──────────────
    public static void sendAppointmentCompletedEmail(List<Appointment__c> completedAppointments) {
        Set<Id> patientIds = new Set<Id>();
        Set<Id> appointmentIds = new Set<Id>();

        for (Appointment__c appt : completedAppointments) {
            if (appt.Patient_Name__c != null) patientIds.add(appt.Patient_Name__c);
            appointmentIds.add(appt.Id);
        }

        Map<Id, Patient__c> patientMap = new Map<Id, Patient__c>([
            SELECT Id, Name, Email__c
            FROM Patient__c
            WHERE Id IN :patientIds
        ]);

        // Get services used
        Map<Id, List<String>> appointmentServices = new Map<Id, List<String>>();
        for (Bill_Line_Item__c item : [
            SELECT Appointment__c, Name
            FROM Bill_Line_Item__c
            WHERE Appointment__c IN :appointmentIds
        ]) {
            if (!appointmentServices.containsKey(item.Appointment__c)) {
                appointmentServices.put(item.Appointment__c, new List<String>());
            }
            appointmentServices.get(item.Appointment__c).add(item.Name);
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();

        for (Appointment__c appt : completedAppointments) {
            if (appt.Patient_Name__c == null) continue;
            Patient__c patient = patientMap.get(appt.Patient_Name__c);
            if (patient == null || patient.Email__c == null) continue;

            List<String> services = appointmentServices.containsKey(appt.Id)
                ? appointmentServices.get(appt.Id)
                : new List<String>{ 'No services recorded' };

            String serviceList = '';
            for (String svc : services) {
                serviceList += '<li>' + svc + '</li>';
            }

            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new List<String>{ patient.Email__c });
            email.setSubject('Appointment Completed — ' + appt.Name);
            email.setHtmlBody(
                '<p>Dear ' + patient.Name + ',</p>' +
                '<p>Thank you for choosing our clinic. Your appointment has been completed.</p>' +
                '<p><strong>Appointment ID:</strong> ' + appt.Name + '</p>' +
                '<p><strong>Actual Start Time:</strong> ' + appt.Actual_Appointment_Date_Time__c + '</p>' +
                '<p><strong>Actual End Time:</strong> ' + appt.Actual_Appointment_End_Date_Time__c + '</p>' +
                '<p><strong>Appointment Outcome:</strong> ' + appt.Appointment_Outcome__c + '</p>' +
                '<p><strong>Services Used:</strong></p>' +
                '<ul>' + serviceList + '</ul>' +
                '<p>We hope to see you again soon!</p>' +
                '<br/>' +
                '<p>Best Regards,</p>' +
                '<p>Clinic Management Team</p>'
            );
            emails.add(email);
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }

    // ─── 5. Outcome Requires New Appointment — Bell to Front Desk ─
    public static void sendRequiresNewAppointmentBell(List<Appointment__c> appointments) {
        // Get all Front Desk users
        List<User> frontDeskUsers = [
            SELECT Id
            FROM User
            WHERE Profile.Name = 'Front Desk Profile'
            AND IsActive = true
        ];

        if (frontDeskUsers.isEmpty()) return;

        Set<String> frontDeskUserIds = new Set<String>();
        for (User u : frontDeskUsers) {
            frontDeskUserIds.add(u.Id);
        }

        Id notifTypeId = getNotificationTypeId('Doctor_Appointment_Notification');

        for (Appointment__c appt : appointments) {
            if (appt.Appointment_Outcome__c != 'Requires New Appointment') continue;

            Messaging.CustomNotification notification = new Messaging.CustomNotification();
            notification.setTitle('New Appointment Required');
            notification.setBody('Patient from appointment ' + appt.Name + ' requires a new appointment in 7+ days.');
            notification.setNotificationTypeId(notifTypeId);
            notification.setTargetId(appt.Id);
            notification.send(frontDeskUserIds);
        }
    }

    // ─── 6. Payment Collected — Email to Patient ──────────────────
    public static void sendPaymentEmail(Id billId) {
        Bill__c bill = [
            SELECT Id, Name, Total_Amount__c, Amount_Paid__c,
                   Balance_Due__c, Status__c, Appointment__c,
                   Appointment__r.Name, Appointment__r.Patient_Name__c,
                   Appointment__r.Patient_Name__r.Name,
                   Appointment__r.Patient_Name__r.Email__c
            FROM Bill__c
            WHERE Id = :billId
            LIMIT 1
        ];

        if (bill.Appointment__r.Patient_Name__r.Email__c == null) return;

        List<Bill_Line_Item__c> lineItems = [
            SELECT Name, Line_Total__c, Is_Paid__c
            FROM Bill_Line_Item__c
            WHERE Bill__c = :billId
        ];

        String serviceList = '';
        for (Bill_Line_Item__c item : lineItems) {
            String paidStatus = item.Is_Paid__c ? 'Paid' : 'Unpaid';
            serviceList += '<tr>' +
                '<td>' + item.Name + '</td>' +
                '<td>' + item.Line_Total__c + '</td>' +
                '<td>' + paidStatus + '</td>' +
                '</tr>';
        }

        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String>{
            bill.Appointment__r.Patient_Name__r.Email__c
        });
        email.setSubject('Payment Received — ' + bill.Appointment__r.Name);
        email.setHtmlBody(
            '<p>Dear ' + bill.Appointment__r.Patient_Name__r.Name + ',</p>' +
            '<p>Your payment for appointment <strong>' + bill.Appointment__r.Name + '</strong> has been received.</p>' +
            '<table border="1" cellpadding="5">' +
            '<thead><tr><th>Service</th><th>Amount</th><th>Status</th></tr></thead>' +
            '<tbody>' + serviceList + '</tbody>' +
            '</table>' +
            '<br/>' +
            '<p><strong>Total Amount:</strong> ' + bill.Total_Amount__c + '</p>' +
            '<p><strong>Amount Paid:</strong> ' + bill.Amount_Paid__c + '</p>' +
            '<p><strong>Remaining Balance:</strong> ' + bill.Balance_Due__c + '</p>' +
            '<br/>' +
            '<p>Thank you for choosing our clinic!</p>' +
            '<p>Best Regards,</p>' +
            '<p>Clinic Management Team</p>'
        );

        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{ email });
    }
}