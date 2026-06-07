table 33066113 "Asset Deployment"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            // AutoIncrement = true;
        }

        field(2; "FA No."; Code[20])
        {
            TableRelation = "Fixed Asset"."No.";

        }

        field(3; "Item No."; Code[20])
        {
            TableRelation = Item."No.";
        }

        field(4; "Description"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Fixed Asset".Description WHERE("No." = FIELD("FA No.")));
        }

        field(5; "Assigned To"; Code[20])
        {
            //TableRelation = Employee."No.";
            FieldClass = FlowField;
            CalcFormula = lookup("Fixed Asset"."Responsible Employee" where("No." = field("FA No.")));
        }
        field(6; "Indent No"; Code[20]) { }
        field(7; "Issue No"; Code[20]) { }

        // 🔥 Actual Usage Location
        field(10; "Building"; Code[20])
        {
            //TableRelation = "Building Master"."Building Code";
        }
        field(11; "Floor"; Enum "Floor No.") { }
        field(12; "Room"; Code[20]) { }

        // 🔥 IT Specific Tracking
        field(20; "Rack No."; Code[20]) { }
        field(21; "Position"; Code[20]) { }

        // 🔥 Device Info
        field(30; "Serial No."; Code[50]) { }
        field(31; "Model No."; Code[50]) { }
        field(32; "IP Address"; Text[30]) { }

        field(40; "Installed Date"; Date) { }
        field(41; Department; Code[20]) { }
        field(50; "Status"; Option)
        {
            OptionMembers = Active,Removed,Shifted;
        }
        field(60; "Deployment Status"; Option)
        {
            OptionMembers = Pending,Deployed;
            trigger OnValidate()
            var
                AssetAssignment: Record "Asset Assignment";
            begin
                if "Deployment Status" = "Deployment Status"::Deployed then begin
                    AssetAssignment.Reset();
                    AssetAssignment.SetRange("FA No.", rec."FA No.");
                    if AssetAssignment.FindFirst() then begin
                        AssetAssignment."Deploy Entry No." := Rec."Entry No.";
                        AssetAssignment."Deployment Status" := AssetAssignment."Deployment Status"::Deployed;
                        AssetAssignment.Modify();
                    end;
                end;
            end;
        }
        field(100; "Approval Status"; Option)
        {
            OptionMembers = Open,Pending,Approved,Rejected;
        }

        field(101; "Requested By"; Code[50]) { }
        field(102; "Approved By"; Code[50]) { }
        field(103; "Approval Date"; DateTime) { }
        field(125; "Remarks"; Text[100]) { }

    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(SK; "FA No.")
        {
            Unique = true;
        }
    }
    trigger OnInsert()
    var
        AssetAssignment: Record "Asset Assignment";
        AssetDeployment: Record "Asset Deployment";
    begin


        // ✅ Generate Entry No manually
        if "Entry No." = 0 then begin
            AssetDeployment.Reset();
            if AssetDeployment.FindLast() then
                "Entry No." := AssetDeployment."Entry No." + 1
            else
                "Entry No." := 1;
        end;

        AssetAssignment.Reset();
        AssetAssignment.SetRange("FA No.", "FA No.");
        if AssetAssignment.FindFirst() then begin
            "Item No." := AssetAssignment."Item No";
            //  Description := AssetAssignment."FA Description";
            "Assigned To" := AssetAssignment."Employee No.";
            Department := AssetAssignment.Department;
            "Installed Date" := Today();
            // 🔥 Set status only if not already deployed
            if "Deployment Status" <> "Deployment Status"::Deployed then
                Validate("Deployment Status", "Deployment Status"::Deployed);
        end;

    end;

}