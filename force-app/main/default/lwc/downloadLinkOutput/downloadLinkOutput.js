import { LightningElement, api } from 'lwc';

export default class DownloadLinkOutput extends LightningElement {
    _value;

    @api
    get value() {
        return this._value;
    }
    set value(val) {
        this._value = val;
        console.log('Value received from lightningType:', val);
        if (val) {
            console.log('publicUrl:', val.publicUrl);
            console.log('quoteName:', val.quoteName);
        }
    }

    get hasValue() {
        return this._value !== undefined && this._value !== null;
    }

    get publicUrl() {
        return this._value?.publicUrl;
    }

    get quoteName() {
        return this._value?.quoteName || 'Quote Document';
    }

    get hasDownloadLink() {
        return this.publicUrl !== undefined && this.publicUrl !== null && this.publicUrl !== '';
    }
}