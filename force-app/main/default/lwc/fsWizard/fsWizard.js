import { LightningElement, api, track } from 'lwc';

export default class FsWizard extends LightningElement {
    @api recordId;
    @track currentStep = '1';

    // Template rendering checks
    get isStep1() { return this.currentStep === '1'; }
    get isStep2() { return this.currentStep === '2'; }
    get isStep3() { return this.currentStep === '3'; }
    get isStep4() { return this.currentStep === '4'; }

    // Utility
    setStep(step) {
        console.log('➡️ Moving to step:', step);
        this.currentStep = step.toString();
    }

    // Event handlers
    handleCsvUploaded() {
        this.setStep(2); // After CSV → Variance
    }

    handleProceedFromDashboard() {
        this.setStep(3); // After Variance → Review
    }

    handleReviewDone() {
        console.log('✅ Review step finished.');
        // Keep user on Review step, Next button will take them to WP-514
        this.setStep(3);
    }

    handleWpGenerated(event) {
        console.log('✅ Workpaper generated:', event.detail.wpId);
        // WP-514 is last step
        this.setStep(4);
    }

    // ✅ New method for "Next" button in Review step
    goToWp514() {
        console.log('➡️ Moving from Review → WP-514');
        this.setStep(4);
    }
}
