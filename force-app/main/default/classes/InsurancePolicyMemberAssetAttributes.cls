public class InsurancePolicyMemberAssetAttributes {

    // Wrapper class that represents the structure of AttributesSelectedValues
    public class MemberAttributes {
        public String adEmail;
        public String adFirstName;
        public String adLastName;
        public String adGender;
    }

    // Method to parse JSON string into MemberAttributes instance
    public static MemberAttributes parseAttributes(String jsonString) {
        if (String.isBlank(jsonString)) {
            return null;
        }
        try {
            return (MemberAttributes) JSON.deserialize(jsonString, MemberAttributes.class);
        } catch (Exception e) {
            System.debug('Failed to parse Attributes JSON: ' + e.getMessage());
            return null;
        }
    }
}
