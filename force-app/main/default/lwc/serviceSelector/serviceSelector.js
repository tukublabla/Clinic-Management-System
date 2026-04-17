import { LightningElement, track, wire, api } from 'lwc';
import getServices from '@salesforce/apex/BillingController.getServices';
import getOrCreateBill from '@salesforce/apex/BillingController.getOrCreateBill';
import { createRecord, getRecordNotifyChange } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ServiceSelector extends LightningElement {

    @api recordId;
    @track rows = [{ id: 1, serviceId: '', quantity: 1 }];
    @track isLoading = false;

    serviceOptions = [];
    servicesMap = {};

    @wire(getServices)
    wiredServices({ data, error }) {
        if (data) {
            this.serviceOptions = data.map(s => ({
                label: s.Name,
                value: s.Id
            }));
            data.forEach(s => {
                this.servicesMap[s.Id] = s.Price__c;
            });
        }
        if (error) {
            this.showToast('Error', 'Failed to load services', 'error');
        }
    }

    get isSingleRow() {
        return this.rows.length === 1;
    }

    addRow() {
        this.rows = [
            ...this.rows,
            { id: Date.now(), serviceId: '', quantity: 1 }
        ];
    }

    removeRow(event) {
        const index = parseInt(event.target.dataset.index);
        this.rows = this.rows.filter((_, i) => i !== index);
    }

    handleServiceChange(event) {
        const index = parseInt(event.target.dataset.index);
        this.rows = this.rows.map((row, i) =>
            i === index ? { ...row, serviceId: event.detail.value } : row
        );
    }

    handleQuantityChange(event) {
        const index = parseInt(event.target.dataset.index);
        const qty = parseInt(event.target.value);
        this.rows = this.rows.map((row, i) =>
            i === index ? { ...row, quantity: qty } : row
        );
    }

    async handleSubmit() {
        const isValid = this.rows.every(r => r.serviceId && r.quantity > 0);
        if (!isValid) {
            this.showToast(
                'Validation Error',
                'Please select a service and enter a valid quantity for all rows',
                'error'
            );
            return;
        }

        this.isLoading = true;

        try {
            const billId = await getOrCreateBill({ appointmentId: this.recordId });

            const promises = this.rows.map(row => {
                return createRecord({
                    apiName: 'Bill_Line_Item__c',
                    fields: {
                        Appointment__c: this.recordId,
                        Service__c: row.serviceId,
                        Quantity__c: row.quantity,
                        Bill__c: billId
                    }
                });
            });

            await Promise.all(promises);

            getRecordNotifyChange([{ recordId: this.recordId }]);

            this.showToast('Success', 'Services added successfully', 'success');
            
            this.dispatchEvent(new CustomEvent('servicesadded', {
                detail: { billId: billId }
            }));

            this.rows = [{ id: 1, serviceId: '', quantity: 1 }];

        } catch (error) {
            this.showToast(
                'Error',
                error.body ? error.body.message : 'Something went wrong',
                'error'
            );
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}