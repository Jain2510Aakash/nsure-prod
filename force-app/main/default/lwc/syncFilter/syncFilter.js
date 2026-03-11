import { LightningElement, track } from 'lwc';
import syncRecords from '@salesforce/apex/SyncController.syncRecords';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class SyncFilter extends LightningElement {
    @track createdFrom;
    @track createdTo;
    @track selectedObject;

    objectOptions = [
        { label: 'Insurance Policy', value: 'Policy' },
        { label: 'Insurance Policy Transaction', value: 'PolicyTransaction' },
        { label: 'Insurance Policy Participant', value: 'MultiClient' }
    ];

    handleChange(event) {
        const field = event.target.dataset.id;

        if (field === 'from') this.createdFrom = event.target.value;
        if (field === 'to') this.createdTo = event.target.value;
        if (field === 'object') this.selectedObject = event.target.value;
    }

    handleSync() {
        debugger;

        // Convert string → Date for comparison
        const fromDate = this.createdFrom ? new Date(this.createdFrom) : null;
        const toDate = this.createdTo ? new Date(this.createdTo) : null;
        const today = new Date();
        today.setHours(0, 0, 0, 0); // compare only date part

        // -------------------------
        // VALIDATION 1: From > Today
        // -------------------------
        if (fromDate && fromDate > today) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'From Date cannot be greater than today',
                    variant: 'error',
                    mode: 'sticky'
                })
            );

            return;
        }

        // -------------------------
        // VALIDATION 2: From > To
        // -------------------------
        if (fromDate && toDate && fromDate > toDate) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'From Date cannot be greater than To Date.',
                    variant: 'error',
                    mode: 'sticky'
                })
            );
            return;
        }

        // (Optional) validate required fields
        if (!this.createdFrom || !this.createdTo || !this.selectedObject) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'All fields are required.',
                    variant: 'error',
                    mode: 'sticky'
                })
            );
            return;
        }



        syncRecords({
            createdFrom: this.createdFrom,
            createdTo: this.createdTo,
            objectName: this.selectedObject
        })
            .then(() => {
                // You can add toast if needed
                console.log('Sync started.');
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Sync started successfully!',
                        variant: 'success',
                    })
                );

                // ---- REFRESH COMPONENT ----
                this.refreshComponent();
            })
            .catch(error => {
                console.error(error);
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Something went wrong while syncing!',
                        variant: 'error',
                        mode: 'sticky'
                    })
                );

            });
    }

    refreshComponent() {
        // Option 1: Reset fields (recommended)
        this.createdFrom = null;
        this.createdTo = null;
        this.selectedObject = null;

        // Option 2: Full page refresh (simple but heavier)
        // window.location.reload();
    }
}