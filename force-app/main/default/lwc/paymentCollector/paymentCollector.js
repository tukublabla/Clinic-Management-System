import { LightningElement, track } from 'lwc';
import searchBillByAppointment from '@salesforce/apex/PaymentController.searchBillByAppointment';
import collectPayment from '@salesforce/apex/PaymentController.collectPayment';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class PaymentCollector extends LightningElement {

    @track searchTerm = '';
    @track bill = null;
    @track noResult = false;
    @track isLoading = false;
    @track selectedIds = [];

    get isCollectDisabled() {
        return this.selectedIds.length === 0;
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
    }

    handleSearch() {
        if (!this.searchTerm) {
            this.showToast('Error', 'Please enter an Appointment ID', 'error');
            return;
        }

        this.bill = null;
        this.noResult = false;
        this.selectedIds = [];

        searchBillByAppointment({ appointmentName: this.searchTerm })
            .then(result => {
                if (result) {
                    this.bill = result;
                } else {
                    this.noResult = true;
                }
            })
            .catch(error => {
                console.error('Search error:', JSON.stringify(error));

                const msg = error?.body?.message || error?.message || 'Error occurred during search';

                this.showToast('Error', msg, 'error');
            });
    }

    handleCheckbox(event) {
        const itemId = event.target.dataset.id;
        const isChecked = event.target.checked;

        if (isChecked) {
            this.selectedIds = [...this.selectedIds, itemId];
        } else {
            this.selectedIds = this.selectedIds.filter(id => id !== itemId);
        }
    }

    handleCollectPayment() {
        if (this.selectedIds.length === 0) return;

        this.isLoading = true;

        collectPayment({ lineItemIds: this.selectedIds })
            .then(() => {
                this.showToast('Success', 'Payment collected successfully', 'success');
                this.selectedIds = [];

                // Refresh bill data
                return searchBillByAppointment({ appointmentName: this.searchTerm });
            })
            .then(result => {
                if (result) {
                    this.bill = result;
                }
            })
            .catch(error => {
                console.error('Payment error:', JSON.stringify(error));

                const msg = error?.body?.message || error?.message || 'Error occurred during payment';

                this.showToast('Error', msg, 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}