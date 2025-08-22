import { LightningElement, track, api } from 'lwc';
import createClaim from '@salesforce/apex/ClaimHandler.createClaim';

export default class FnolMultiStepForm extends LightningElement {
  @track stepIndex = 0;
  @track isFinalSuccess = false;
  @track claimNumber='';
  @track claimId='';
  @track claimWrapper = {
    accountId:'',
    insurancePolicyId:'',
    insurancePolicyAssetId:'',
    incidentDescription: '',
    incidentCategory: '',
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

  _value;
  @api
  set value(val) {
    this._value = val;
    console.log(val);
    if (val) {
      this.claimWrapper.insurancePolicyId = val.insurancePolicyId;
      this.claimWrapper.insurancePolicyAssetId = val.insurancePolicyAssetId;
      this.claimWrapper.incidentDescription = val.incidentDescription;
      this.claimWrapper.incidentCategory = val.incidentCategory;
    }
  }
  get value() {
    return this._value;
  }


  handleChildChange(event) {
    const { field, value } = event.detail;
    this.claimWrapper[field] = value;

    // Optionally notify external systems or agents
    this.dispatchEvent(new CustomEvent('valuechange', {
      detail: { value: this.claimWrapper }
    }));
  }

  handleNext(event) {
    Object.assign(this.claimWrapper, event.detail);
    this.stepIndex++;
  }

  handlePrev() {
    this.stepIndex--;
  }

  handleFinalSubmit(event) {
    Object.assign(this.claimWrapper, event.detail);

    console.log('🧾 Final payload:', JSON.stringify(this.claimWrapper, null, 2));

    createClaim({
      claimStr: JSON.stringify(this.claimWrapper),
      recordId: this._value?.accountId
    }).then(result => {
      console.log('✅ Claim created:', result.message);
      this.claimNumber = result.claimNumber;
      this.claimId = result.claimId;
      this.isFinalSuccess = true;
      this.stepIndex = -1;
    }).catch(error => {
      console.error('❌ Error creating claim:', error);
    });
  }

  get isStep1() { return this.stepIndex === 0; }
  get isStep2() { return this.stepIndex === 1; }
  get isStep3() { return this.stepIndex === 2; }
  get isStep4() { return this.stepIndex === 3; }
}