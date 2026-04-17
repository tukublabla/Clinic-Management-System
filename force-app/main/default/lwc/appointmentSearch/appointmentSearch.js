import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import searchAppointment from '@salesforce/apex/DoctorController.searchAppointment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AppointmentSearch extends NavigationMixin(LightningElement) {

    @track searchTerm = '';
    @track notFound = false;

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        this.notFound = false;
    }

    handleSearch() {
        if (!this.searchTerm) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Please enter an Appointment ID',
                    variant: 'error'
                })
            );
            return;
        }

        searchAppointment({ appointmentName: this.searchTerm })
            .then(recordId => {
                if (recordId) {
                    this[NavigationMixin.Navigate]({
                        type: 'standard__recordPage',
                        attributes: {
                            recordId: recordId,
                            actionName: 'view'
                        }
                    });
                } else {
                    this.notFound = true;
                }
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
}