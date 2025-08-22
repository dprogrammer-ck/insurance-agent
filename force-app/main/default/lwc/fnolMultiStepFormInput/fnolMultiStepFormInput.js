import { LightningElement, track, api } from 'lwc';
import createClaim from '@salesforce/apex/ClaimHandler.createClaim';

export default class FnolMultiStepForm extends LightningElement {
   @track stepIndex = 0;

  // Main object to collect all data
  claimWrapper = {
    incidentDescription: '',
    incidentDescriptionCategory: '',
    incidentDate: '',
    incidentTime: '',
    incidentSourceFire: '',
    incidentLocation: '',
    driverAccountId: '',
    isOtherDriver: false,
    otherDriverFirstName: '',
    otherDriverLastName: '',
    isDriverInjured: '',
    driverInjuryDescription: '',
    descriptionOfDamage: '',
    currentVehicleLocation: '',
    claimDocuments: []
  };

  handleNext(event) {
    // Update claimWrapper with child component values
    Object.assign(this.claimWrapper, event.detail);
    this.stepIndex++;
  }

  handlePrev() {
    this.stepIndex--;
  }

  handleFinalSubmit(event) {
    // Merge last step values (files)
    event.preventDefault();
    event.stopPropagation();
    Object.assign(this.claimWrapper, event.detail);

    // Fire valuechange for Copilot / LightningType
    this.dispatchEvent(new CustomEvent('valuechange', {
      detail: { value: this.claimWrapper }
    }));
  }
  


  get isStep1() { return this.stepIndex === 0; }
  get isStep2() { return this.stepIndex === 1; }
  get isStep3() { return this.stepIndex === 2; }
  get isStep4() { return this.stepIndex === 3; }
}
