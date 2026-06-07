page 33066361 "Payroll Subpage"
{
    PageType = ListPart;
    SourceTable = "Payroll Line";
    ApplicationArea = all;
    Editable = false;
    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Employee No."; Rec."Employee No.") { }
                field(Name; Rec.Name) { }
                field("Total Days"; Rec."Total Days") { }
                field(PaidDays; Rec.PaidDays)
                {
                    StyleExpr = PaidDaysTxt;
                }

                field("Present Days"; Rec."Present Days") { }
                field("Weekly Off"; Rec."Weekly Off") { }
                field(Holiday; Rec.Holiday) { }
                field("Absent Days"; Rec."Absent Days") { }
                field("Leave Days"; Rec."Leave Days") { }
                field("Half Days"; Rec."Half Days") { }
                field("Overtime Hours"; Rec."Overtime Hours") { Visible = false; }
                field("Late Count"; Rec."Late Count") { Visible = false; }
                field("Gross Salary"; Rec."Gross Salary") { Editable = false; }
                field("Total Deduction"; Rec."Total Deduction") { Editable = false; }
                field("Net Salary"; Rec."Net Salary") { Editable = false; }
            }
        }
    }

    var
        PaidDaysTxt: Text;

    trigger OnAfterGetRecord()
    begin
        PaidDaysTxt := GetPaidDaysStyle();
    end;

    local procedure GetPaidDaysStyle(): Text
    begin
        if Rec."Total Days" = 0 then
            exit('');

        if Rec.PaidDays = Rec."Total Days" then
            exit('Favorable')     // 🟢 Green
        else
            exit('Attention');    // 🔴 Red
    end;
}