page 33066362 "Payroll List"
{
    PageType = List;
    SourceTable = "Payroll Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Payroll Card";

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Payroll No."; Rec."Payroll No.") { }
                // field(Month; Rec.Month) { }
                // field(Year; Rec.Year) { }
                field("Salary Cycle Code"; Rec."Salary Cycle Code") { }
                field("Posting Date"; Rec."Posting Date") { }
                field(Status; Rec.Status) { StyleExpr = StatusStyle; }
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