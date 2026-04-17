import { LightningElement, track, wire } from 'lwc';
import getDoctors from '@salesforce/apex/NurseController.getDoctors';
import getPatients from '@salesforce/apex/NurseController.getPatients';
import createAppointment from '@salesforce/apex/NurseController.createAppointment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex'; // ✅ Added for auto-refresh

export default class AppointmentForm extends LightningElement {

    @track patientId = '';
    @track doctorId = '';
    @track appointmentDateTime = '';
    @track isNewPatientModalOpen = false; // ✅ Controls modal visibility

    doctorOptions = [];
    patientOptions = [];
    wiredPatientsResult; // ✅ Stores wire result for refreshApex

    @wire(getDoctors)
    wiredDoctors({ error, data }) {
        if (data) {
            this.doctorOptions = data.map(doc => ({
                label: doc.Name,
                value: doc.Id
            }));
        } else if (error) {
            console.error('getDoctors error:', error);
        }
    }

    // ✅ Changed to capture the full provisioned result for refreshApex
    @wire(getPatients)
    wiredPatients(result) {
        this.wiredPatientsResult = result;
        if (result.data) {
            this.patientOptions = result.data.map(p => ({
                label: p.Name,
                value: p.Id
            }));
        } else if (result.error) {
            console.error('getPatients error:', result.error);
        }
    }

    // ✅ Toggles the Child Component Modal
    togglePatientForm() {
        this.isNewPatientModalOpen = !this.isNewPatientModalOpen;
    }

    // ✅ Handles the 'patientcreated' event from Child
    handleNewPatientSuccess(event) {
        const newPatientId = event.detail.patientId;
        
        // 1. Close the modal
        this.isNewPatientModalOpen = false; 
        
        // 2. Auto-select the newly created patient
        this.patientId = newPatientId; 
        
        // 3. Refresh the patient dropdown list from Salesforce
        return refreshApex(this.wiredPatientsResult);
    }

    handleChange(event) {
        const field = event.target.dataset.field;
        this[field] = event.detail.value || event.target.value;
    }

    handleSubmit() {
        if (!this.patientId || !this.doctorId || !this.appointmentDateTime) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Validation Error',
                    message: 'Please fill in all fields before booking.',
                    variant: 'warning'
                })
            );
            return;
        }

        createAppointment({
            patientId: this.patientId,
            doctorId: this.doctorId,
            appointmentDateTime: new Date(this.appointmentDateTime).toISOString()
        })
        .then(() => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Appointment Created Successfully',
                    variant: 'success'
                })
            );
            this.resetForm();
        })
        .catch(error => {
                console.error(error); 
                if (error.body?.message) {
                    console.error('Error details:', JSON.stringify(error.body));
                    this.showToast('Error', error.body?.message || 'Error occurred', 'error');
            
                }
                else if (error.body?.pageErrors && error.body.pageErrors.length > 0) {
                    this.showToast('Error', error.body.pageErrors[0].message || 'Error occurred', 'error');
                }
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    resetForm() {
        this.patientId = '';
        this.doctorId = '';
        this.appointmentDateTime = '';
    }
}