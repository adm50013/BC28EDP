page 33066115 "Asset Movement Ledger"
{
    PageType = List;
    SourceTable = "Asset Movement Ledger";
    ApplicationArea = All;
    UsageCategory = History;
    //Editable = false;
    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("FA No."; Rec."FA No.") { }
                field("Item No."; Rec."Item No.") { }
                field(Department; Rec.Department) { }
                field(Description; Rec.Description) { }
                field("Movement Type"; Rec."Movement Type") { StyleExpr = MovementStyle; }

                field("From Employee"; Rec."From Employee") { }
                field("From Emp Name"; Rec."From Emp Name") { }
                field("To Employee"; Rec."To Employee") { }
                field("To Emp Name"; Rec."To Emp Name") { }
                field("Posting Date"; Rec."Posting Date") { }
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        case Rec."Movement Type" of
            Rec."Movement Type"::Deployment:
                MovementStyle := 'Favorable';   // 🟢 Green

            Rec."Movement Type"::Transfer:
                MovementStyle := 'Ambiguous';   // 🟡 Yellow

            Rec."Movement Type"::Return:
                MovementStyle := 'Standard';    // 🔵 Neutral
        end;
    end;


    var
        MovementStyle: Text;
}