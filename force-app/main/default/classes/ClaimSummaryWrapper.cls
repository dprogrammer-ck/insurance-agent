/**
 * @description       : 
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 22-08-2025
 * @last modified by  : Debmallya Pathak
**/
public class ClaimSummaryWrapper {
    public ClaimSummary claimSummary;

    public class ClaimSummary {
        public BasicInfo basicInfo;
        public CustomerInfo customerInfo;
        public PolicyDetails policyDetails;
        public List<InsuredAsset> insuredAssets;
        public List<ClaimParticipant> claimParticipants;
        public List<CoverageDetail> coverageDetails;
        public IncidentDetails incidentDetails;
    }

    public class BasicInfo {
        public String claimNumber;
        public String claimStatus;
        public String claimType;
        public String severity;
        public String lossType;
        public Date initiationDate;
        public Double estimatedAmount;
        public Double actualAmount;
        public Double approvedAmount;
        public String currencyCode;
    }

    public class CustomerInfo {
        public String customerName;
    }

    public class PolicyDetails {
        public String policyName;
        public String policyType;
        public Double annualPremium;
        public Double monthlyPremium;
        public Double standardPremiumAmount;
        public Double standardFeeAmount;
        public Double standardTaxAmount;
        public Double totalStandardAmount;
        public String paymentFrequency;
    }

    public class InsuredAsset {
        public String assetName;
    }

    public class ClaimParticipant {
        public String participantName;
        public List<String> roles;
        public Boolean isInjured;
        public Boolean isPrimaryInsured;
    }

    public class CoverageDetail {
        public String coverageName;
        public List<Finance> finances;
    }

    public class Finance {
        public String description;
        public String status;
        public String type;
        public Double lossReserveAmount;
        public Double expenseReserveAmount;
    }

    public class IncidentDetails {
        public IncidentLocation incidentLocation;
        public Boolean authoritiesNotified;
        public String firstNoticeChannel;
        public Boolean isDrivable;
    }

    public class IncidentLocation {
        public String state;
        public String country;
    }

    
}
