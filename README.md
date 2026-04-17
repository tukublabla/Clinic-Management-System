# Clinic Management App

A comprehensive Salesforce-based clinic management system built using Salesforce DX. This application provides tools for managing appointments, patient information, billing, payments, and staff management in a healthcare environment.

## 📋 Project Overview

**Clinic Management App** is a Salesforce solution designed to streamline healthcare operations including appointment scheduling, consultation tracking, billing management, and staff coordination. The application is built with Lightning Web Components (LWC) for a modern user experience and Apex for server-side business logic.

- **API Version**: 66.0
- **Build Tool**: Salesforce DX (SFDX)
- **Repository**: https://github.com/tukublabla/Clinic-Management-System

## 🏗️ Project Structure

```
force-app/
├── main/
│   └── default/
│       ├── classes/              # Apex Controllers & Services
│       ├── lwc/                  # Lightning Web Components
│       ├── objects/              # Custom Objects
│       ├── permissionsets/        # Permission Sets
│       ├── profiles/             # Profiles
│       ├── triggers/             # Apex Triggers
│       ├── layouts/              # Page Layouts
│       ├── tabs/                 # Custom Tabs
│       └── ...                   # Other Metadata
```

## 🔧 Core Components

### Apex Classes

- **AppointmentController**: Manages appointment operations including retrieving appointments, marking no-shows, and handling scheduling logic
- **AppointmentTriggerHandler**: Business logic triggered by appointment record changes
- **DoctorController**: Manages doctor-related operations and availability
- **NurseController**: Handles nurse staff management
- **BillingController**: Manages billing operations and invoicing
- **BillLineItemService**: Handles billing line item calculations and management
- **BillLineItemTriggerHandler**: Triggers for billing line item records
- **PaymentController**: Processes and manages payment transactions
- **NotificationService**: Manages notifications and alerts for staff and patients
- **StatusController**: Manages workflow statuses and state transitions

### Triggers

- **AppointmentTrigger**: Executes appointment-related business processes
- **BillLineItemTrigger**: Handles billing line item validations and updates

### Lightning Web Components (LWC)

| Component | Purpose |
|-----------|---------|
| **appointmentForm** | Form for creating and editing appointments |
| **appointmentSearch** | Search and filter appointments |
| **completeConsultation** | Complete consultation workflow |
| **doctorAppointments** | View doctor's scheduled appointments |
| **doctorNotes** | Manage clinical notes and observations |
| **missedAppointments** | Track and manage missed appointments |
| **noShowAppointments** | Monitor no-show patterns |
| **nurseWorkspace** | Nurse dashboard and task management |
| **patientForm** | Patient registration and information management |
| **paymentCollector** | Collect and process patient payments |
| **serviceSelector** | Service selection and booking interface |
| **startConsultation** | Initiate consultations with patients |
| **updateConsultation** | Update ongoing consultation records |

### Custom Objects

- **Account**: Base patient/organization information
- Additional custom objects defined in `force-app/main/default/objects/`

### Permission Sets & Profiles

**Permission Sets** (for granular permissions):
- Doctor_Access
- Doctor_Permission
- Doctor_Permissions
- Front_Desk_Permissions
- FrontDesk_Access
- Experience_Profile_Manager

**Profiles** (role-based access):
- Admin
- Doctor Profile
- Doctor
- Front Desk Profile
- Frontdesk Staff
- Plus 40+ additional profiles for various user types

## 🚀 Getting Started

### Prerequisites

- [Salesforce CLI](https://developer.salesforce.com/tools/sfdxcli)
- [Visual Studio Code](https://code.visualstudio.com/) with Salesforce Extensions
- Git
- A Salesforce Developer Org or Sandbox environment

### Installation

1. **Clone the repository**
   `bash
   git clone https://github.com/tukublabla/Clinic-Management-System.git
   cd Clinic-Management-System
   `

2. **Install dependencies**
   `bash
   npm install
   `

3. **Authorize your Salesforce org**
   `bash
   sf org login web
   `

4. **Push the source code to your org**
   `bash
   sf project deploy start
   `

## 📦 Deployment

### Deploy All Components

`bash
sf project deploy start
`

### Deploy Using Manifest

`bash
sf project deploy start --manifest manifest/package.xml
`

### Retrieve Components

`bash
sf project retrieve start --manifest manifest/package.xml
`

## 🧪 Testing & Validation

### Run Linting

`bash
npm run lint
`

### Run Unit Tests

`bash
npm run test:unit
`

### Watch Mode (auto-retest on changes)

`bash
npm run test:unit:watch
`

### Code Coverage

`bash
npm run test:unit:coverage
`

### Format Code

`bash
npm run prettier
`

## 📊 Key Features

- ✅ **Appointment Management**: Create, schedule, and track patient appointments
- ✅ **Consultation Tracking**: Start, update, and complete consultations
- ✅ **No-Show Management**: Identify and manage missed appointments
- ✅ **Billing System**: Generate and manage billing records and line items
- ✅ **Payment Processing**: Collect and track patient payments
- ✅ **Staff Management**: Manage doctors, nurses, and front desk staff
- ✅ **Patient Records**: Maintain comprehensive patient information
- ✅ **Role-Based Access**: Multiple profiles for different user types (Admin, Doctor, Nurse, Front Desk)
- ✅ **Notifications**: Alert system for appointments and updates
- ✅ **Modern UI**: Built with Lightning Web Components for responsive design

## 📝 API Version

- Salesforce API Version: **66.0**
- Minimum supported version for LWC and Apex features

## 🛠️ Development Workflow

1. Create a feature branch
2. Make changes to Apex classes or LWC components
3. Run tests: `npm run test:unit`
4. Run linting: `npm run lint`
5. Format code: `npm run prettier`
6. Deploy to org: `sf project deploy start`
7. Create a pull request

## 📦 Manifest File

The `manifest/package.xml` file contains a list of all components that can be retrieved or deployed:

- Apex Classes
- Apex Triggers
- Lightning Web Components
- Custom Objects
- Permission Sets
- Profiles
- Workflows and other metadata

## 🔐 Security & Compliance

- Role-based access control via profiles and permission sets
- Trigger handlers for data validation
- Service layer pattern for business logic
- Audit trails through Salesforce standard features

## 📚 Documentation

- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
- [Lightning Web Components Guide](https://developer.salesforce.com/docs/component-library/documentation/en/lwc)
- [Apex Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/apex_intro.htm)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/YourFeature`)
3. Commit your changes (`git commit -m 'Add YourFeature'`)
4. Push to the branch (`git push origin feature/YourFeature`)
5. Open a Pull Request

## 📧 Support

For questions or issues, please create an issue in the GitHub repository.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👤 Author

**Clinic Management System Development Team**

---

**Last Updated**: April 17, 2026
