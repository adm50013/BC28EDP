tableextension 33066359 EmployeeExt extends Employee
{
    fields
    {
        field(50000; "HR Group Code"; Code[20])
        {
            TableRelation = "HR Group";
        }

        field(50001; "Payroll Group Code"; Code[20])
        {
            TableRelation = "Salary Structure Header";
        }

        field(50002; "Leave Group Code"; Code[20])
        {
            TableRelation = "Leave Group";
        }
        field(50003; "PF Applicable"; Boolean) { }
        field(50004; "UAN No."; Code[20]) { DataClassification = CustomerContent; }
        field(50005; "PF Join Date"; Date) { }
        field(50006; "PAN No."; Code[20]) { DataClassification = CustomerContent; }
        field(50007; "PF Voluntary"; Boolean) { }
        field(50008; "PF Auto Assigned"; Boolean) { }
        field(50009; "PF Override"; Boolean)
        {
            trigger OnValidate()
            begin
                if "PF Override" then
                    Rec.TestField("PF Base Limit")
                else
                    "PF Base Limit" := 0.0;
            end;
        }
        field(50010; "PF Base Limit"; Decimal) { }// Default 15000
        field(50012; "VPF %"; Decimal) { }//
        field(50014; "ESI Applicable"; Boolean) { }
        field(50016; "ESI No."; Code[20]) { }




        field(50020; "Designation Code"; Code[20])
        {
            TableRelation = "Designation";

        }
        field(50030; "Full Name"; Text[150])
        {
            Editable = false;
        }
        field(50106; "Payment Method"; Option)
        {
            OptionMembers = Bank,Cash,Cheque;
        }
        field(50107; "IFSC Code"; Code[20])
        {

        }
        modify("First Name")
        {
            trigger OnAfterValidate()
            begin
                UpdateFullName();
            end;
        }
        modify("Middle Name")
        {
            trigger OnAfterValidate()
            begin
                UpdateFullName();
            end;
        }
        modify("Last Name")
        {
            trigger OnAfterValidate()
            begin
                UpdateFullName();
            end;
        }
        modify("Post Code")
        {
            trigger OnAfterValidate()
            var
                PinMgt: Codeunit "PIN Code Management";
                PostOfficeAPI: Codeunit PostalAPIClient;
            begin
                PostOfficeAPI.TestBCGateway();
                PinMgt.EnsurePostCodeExists(Rec."Post Code");

                PinMgt.UpdateEmployeeAddress(Rec);
            end;
        }





    }
    local procedure UpdateFullName()
    begin
        "Full Name" := DelChr(
            StrSubstNo('%1 %2 %3',
                "First Name",
                "Middle Name",
                "Last Name"),
            '<>',
            ' ');
    end;
}