table 33066119 "Material Indent Header"
{
    DataClassification = ToBeClassified;
    DrillDownPageId = "Material Indent List";
    LookupPageId = "Material Indent List";

    fields
    {
        field(1; "No."; Code[20])
        {
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(2; "Date"; Date)
        {
            DataClassification = CustomerContent;
        }

        field(3; "Requester ID"; Code[20])
        {
            TableRelation = Employee."No.";
            trigger OnValidate()
            var
                DefaultDim: Record "Default Dimension";
            begin
                // 🔥 Get Department Dimension from Employee
                DefaultDim.Reset();
                DefaultDim.SetRange("Table ID", DATABASE::Employee);
                DefaultDim.SetRange("No.", "Requester ID");
                DefaultDim.SetRange("Dimension Code", 'DEPARTMENT');

                if DefaultDim.FindFirst() then
                    "Department Code" := DefaultDim."Dimension Value Code"
                else
                    "Department Code" := ''; // optional
            end;
        }

        field(4; "Requester Name"; Text[100])
        {
            FieldClass = FlowField;
            CalcFormula = lookup(Employee."First Name" WHERE("No." = FIELD("Requester ID")));
        }

        field(5; "Department Code"; Code[20])
        {
            TableRelation = "Dimension Value".Code WHERE("Dimension Code" = CONST('DEPARTMENT'));
        }

        field(6; "Location Code"; Code[10])
        {
            TableRelation = Location.Code;
        }

        field(7; "Status"; Option)
        {
            OptionMembers = Open,"Pending Approval",Approved,Rejected,Cancelled,Closed;
            Editable = false;
        }

        field(8; "Remarks"; Text[250]) { }

        field(9; "No. Series"; Code[20]) { }

        field(10; "Approval User ID"; Code[50])
        {
            TableRelation = User."User Name";
            Editable = false;
        }

        field(11; "Approval Date"; Date)
        {
            Editable = false;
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
        MaterialIndentCU: Codeunit "Material Indent CU";
    begin
        if "No." = '' then begin
            // "No." := MaterialIndentCU.GetNextNo('M-IND');
            MaterialSetup.Get();
            MaterialSetup.TestField("Material Indent Nos.");
            "No." := NoSeriesManagementCU.GetNextNo(MaterialSetup."Material Indent Nos.", WorkDate());

        end;
    end;
}