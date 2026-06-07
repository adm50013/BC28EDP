table 33066124 "Purchase Indent Header"
{
    fields
    {
        field(1; "No."; Code[20]) { }

        field(2; "Indent No."; Code[20])
        {
            TableRelation = "Material Indent Header"."No.";
        }

        field(3; "Date"; Date) { }

        field(4; "Status"; Option)
        {
            OptionMembers = Open,"Pending Approval",Approved,Rejected,Converted,Cancelled;
            // OptionMembers = Open,"Pending Approval",Approved,Rejected,Cancelled,Closed;
        }
        field(8; "Remarks"; Text[250]) { }
        field(10; "Vendor No."; Code[20])
        {
            TableRelation = Vendor."No.";
        }

        field(11; "Vendor Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Vendor.Name WHERE("No." = FIELD("Vendor No.")));
        }

    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        NoSeriesManagementCU: Codeunit "No. Series";
        MaterialSetup: Record "Material Setup";
    begin
        if "No." = '' then begin

            MaterialSetup.Get();
            MaterialSetup.TestField("Purchase Indent Nos.");
            "No." := NoSeriesManagementCU.GetNextNo(MaterialSetup."Purchase Indent Nos.", WorkDate());

        end;
    end;
}