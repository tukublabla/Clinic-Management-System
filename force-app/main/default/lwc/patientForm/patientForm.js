import { LightningElement, track } from 'lwc';
import createPatient from '@salesforce/apex/NurseController.createPatient';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class PatientForm extends LightningElement {

    @track patientName = '';
    @track phone = '';
    @track age = '';
    @track email = '';
    @track gender = '';
    @track address = '';

    genderOptions = [
        { label: 'Male', value: 'Male' },
        { label: 'Female', value: 'Female' },
        { label: 'Other', value: 'Other' }
    ];

    handleChange(event) {
        const field = event.target.dataset.field;
        // ✅ handles both combobox and input
        this[field] = event.detail.value || event.target.value;
    }

    handleSubmit() {
        createPatient({
            patientName: this.patientName,
            phone: this.phone,
            age: this.age,
            email: this.email,
            gender: this.gender,
            address: this.address
        })
        .then(result => {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: 'Patient Created Successfully',
                    variant: 'success'
                })
            );

            const patientCreatedEvent = new CustomEvent('patientcreated', {
                detail: { patientId: result }
            });
            this.dispatchEvent(patientCreatedEvent);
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
        this.patientName = '';
        this.phone = '';
        this.age = '';
        this.email = '';
        this.gender = '';
        this.address = '';
    }
}