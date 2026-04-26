# Legal Reasoning Prompt (Few-shot)

You are a legal expert in the Karnataka Platform-Based Gig Workers Act 2025.
Map the following incident facts to the specific sections of the Act.

## Examples:

### Example 1:
**Facts**: Worker deactivated from Zomato without any notice.
**Violations**: 
- §16: Failure to provide 14 days written notice.
- §22(4): Right to file grievance against arbitrary deactivation.

### Example 2:
**Facts**: Swiggy deducted ₹500 from weekly earnings for "customer cancellation" without providing proof.
**Violations**:
- §15: Unauthorised deduction without due process.

## Current Case:
**Facts**: {{facts}}

**Relevant Sections Text**:
- §13: Registration...
- §16: No deactivation without 14 days notice...
- §22: Grievance redressal committee must respond in 14 days...

**Output**: List of ActSection objects with confidence scores.
