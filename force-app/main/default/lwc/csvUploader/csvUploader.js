import { LightningElement, api, track } from 'lwc';
import importLineItems from '@salesforce/apex/CSVImporter.importLineItems';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class CsvUploader extends LightningElement {
    @api recordId;  // Financial Statement Id
    @track previewRows = [];
    @track headers = [];
    @track isLoading = false;

    fileContent;

    handleFileUpload(event) {
        if (event.target.files.length > 0) {
            let file = event.target.files[0];
            let reader = new FileReader();
            reader.onload = () => {
                this.fileContent = reader.result;
                let allRows = this.fileContent.split('\n');
                this.headers = allRows[0].split(',');
                this.previewRows = allRows.slice(1, 6).map((r, i) => {
                    let values = r.split(',');
                    let rowObj = {};
                    this.headers.forEach((h, j) => rowObj[h.trim()] = values[j] || '');
                    rowObj._rowKey = i;
                    return rowObj;
                });
            };
            reader.readAsText(file);
        }
    }

    handleUpload() {
        if (!this.fileContent) {
            this.showToast('Error', 'Please upload a CSV file first.', 'error');
            return;
        }

        this.isLoading = true;
        importLineItems({ csvContent: this.fileContent, statementId: this.recordId })
            .then(() => {
                this.isLoading = false;
                this.showToast('Success', 'CSV uploaded successfully!', 'success');

                // 🔹 Clear memory after successful upload (prevents duplicates)
                this.fileContent = null;
                this.previewRows = [];
                this.headers = [];

                // 🔹 Tell the wizard to go to the next step
                this.dispatchEvent(new CustomEvent('uploaded'));
            })
            .catch(error => {
                this.isLoading = false;
                console.error('Upload error:', error);
                const message =
                    error?.body?.message || error?.message || 'Unknown error';
                this.showToast('Error uploading CSV', message, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}
