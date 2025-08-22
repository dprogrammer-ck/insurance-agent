import { LightningElement, api,track } from 'lwc';
import getPolicyName from '@salesforce/apex/ClaimHandler.getPolicyName';

export default class FinalClaimSuccessCard extends LightningElement {
    @api claimNumber;
    @api claimId;
    @api claimData = {};
    @track localData = {
        policyName:''
    };

    get claimUrl() {
        console.log(this.claimId)
        console.log(this.claimNumber)
        if (!this.claimId) {
            return '';
        }
        return `https://cl1742369518279.lightning.force.com/lightning/r/Claim/${this.claimId}/view`;
    }
    connectedCallback(){

        console.log(this.claimData.insurancePolicyId);
       getPolicyName({insurancePolicyId: this.claimData.insurancePolicyId}).then((policyName)=>{
            console.log(policyName);
            this.localData.policyName = policyName;
        }).catch((error)=>{
            console.log(error);})
        this.localData = { ...this.localData, ...this.claimData };

    }
}
