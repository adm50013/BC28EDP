page 33066416 "Payroll Variable Entry List"
{
    PageType = List;
    SourceTable = "Payroll Variable Entry";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Payroll Variable Entry Card";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Salary Cycle Code"; Rec."Salary Cycle Code") { }
                field(Month; Rec.Month) { }
                field(Year; Rec.Year) { }
                field("Componant Code"; Rec."Componant Code") { }
                field(Description; Rec.Description) { }

                // field("Payroll Start Date"; Rec."Payroll Start Date") { }
                // field("Payroll End Date"; Rec."Payroll End Date") { }
                field(Status; Rec.Status)
                {
                    StyleExpr = StatusStyle;

                }
            }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        if Rec.Status = Rec.Status::Posted then
            StatusStyle := 'Favorable'   // ✅ Green
        else
            StatusStyle := 'Unfavorable'; // ❌ Red
    end;


}