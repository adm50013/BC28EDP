page 33066414 "Statutory Payment Details"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Statutory Payment Line";
    Editable = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Payment No."; Rec."Payment No.")
                {

                }
                field("Employee No."; Rec."Employee No.") { }
                field(Name; Rec.Name) { }
                field("Payroll No."; Rec."Payroll No.") { }
                field("Component Code"; Rec."Component Code") { }
                field("Statutory Type"; Rec."Statutory Type") { }
                field(Type; Rec.Type) { }
                field(Amount; Rec.Amount) { }

            }
        }
        area(Factboxes)
        {

        }
    }

    actions
    {
        area(Processing)
        {
            // action(ActionName)
            // {

            //     trigger OnAction()
            //     begin

            //     end;
            // }
        }
    }
}