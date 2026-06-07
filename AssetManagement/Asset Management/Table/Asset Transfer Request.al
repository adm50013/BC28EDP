table 33066115 "Asset Transfer Request"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            //  AutoIncrement = true;
        }

        field(2; "FA No."; Code[20]) { }
        field(3; "Item No."; Code[20]) { }
        field(4; "Description"; text[100]) { }
        field(5; "Indent No"; Code[20]) { }
        field(6; "Issue No"; Code[20]) { }

        field(10; "From Employee"; Code[20]) { }
        field(11; "To Employee"; Code[20]) { }
        field(12; "Department"; Code[20]) { }
        field(13; "From Employee Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."First Name" where("No." = field("From Employee")));
        }
        field(14; "To Employee Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."First Name" where("No." = field("To Employee")));
        }

        field(20; "From Building"; Code[20]) { }
        field(21; "To Building"; Code[20]) { }
        field(22; "To Floor"; Enum "Floor No.") { }
        field(23; "To Room"; Code[20]) { }

        field(30; "Request Date"; DateTime) { }

        field(40; "Status"; Option)
        {
            OptionMembers = Open,"Pending For Approval",Approved,Rejected;
        }

        field(41; "Approved Date"; DateTime) { }

        field(50; "Remarks"; Text[100]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        AssetAssignment: Record "Asset Assignment";
        AssetTransferRequest: Record "Asset Transfer Request";
    begin


        // ✅ Generate Entry No manually
        if "Entry No." = 0 then begin
            AssetTransferRequest.Reset();
            if AssetTransferRequest.FindLast() then
                "Entry No." := AssetTransferRequest."Entry No." + 1
            else
                "Entry No." := 1;
        end;

        AssetAssignment.Reset();
        AssetAssignment.SetRange("FA No.", "FA No.");
        if AssetAssignment.FindFirst() then begin
            "Item No." := AssetAssignment."Item No";
            //  Description := AssetAssignment."FA Description";
            "From Employee" := AssetAssignment."Employee No.";
            Department := AssetAssignment.Department;
            "Request Date" := CurrentDateTime;
            // 🔥 Set status only if not already deployed
            Status := Status::"Pending For Approval";
        end;

    end;

    trigger OnModify()
    var
        AssetLifecycleMng: Codeunit "Asset Lifecycle Mgt";

    begin
        Rec."Approved Date" := CurrentDateTime;
        Rec.Modify();
        AssetLifecycleMng.TransferAssetFromRequest(Rec);

    end;

}