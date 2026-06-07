page 33066402 "Statutory Payment List"
{
    PageType = List;
    SourceTable = "Statutory Payment Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Statutory Payment Card";
    Caption = 'PF / ESI Payments';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Payment No."; Rec."Payment No.") { }
                field("Statutory Cycle Code"; Rec."Statutory Cycle Code") { }
                field("Statutory Type"; Rec."Statutory Type") { }
                field("Posting Date"; Rec."Posting Date") { }

                field("From Date"; Rec."From Date") { }
                field("To Date"; Rec."To Date") { }

                field("Total Employee Contribution"; Rec."Total Employee Contribution") { }
                field("Total Employer Contribution"; Rec."Total Employer Contribution") { }
                field("Total Amount"; Rec."Total Amount") { }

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