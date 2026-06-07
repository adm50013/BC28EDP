page 33066397 "Leave Application List"
{
    PageType = List;
    SourceTable = "Leave Application";
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Employee No."; Rec."Employee No.") { }
                field("Leave Type"; Rec."Leave Type") { }
                field("From Date"; Rec."From Date") { }
                field("To Date"; Rec."To Date") { }
                field("No. of Days"; Rec."No. of Days") { }
                field(Status; Rec.Status) { }
            }
        }
    }

    actions
    {
        area(processing)
        {
            // action(Approve)
            // {
            //     Caption = 'Approve';

            //     trigger OnAction()
            //     begin
            //         Rec.Status := Rec.Status::Approved;
            //         Rec."Approved By" := UserId;
            //         Rec."Approved Date" := Today;
            //         Rec.Modify();
            //     end;
            // }
            action(Approve)
            {
                Caption = 'Approve';

                trigger OnAction()
                var
                    LeaveMgt: Codeunit "Leave Allocation Mgt";
                begin
                    if Rec.Status <> Rec.Status::Open then
                        Error('Only open requests can be approved');

                    // 🔹 Check balance
                    if LeaveMgt.GetLeaveBalance(Rec."Employee No.", Rec."Leave Type") < Rec."No. of Days" then
                        Error('Insufficient leave balance');

                    // 🔹 Consume leave
                    LeaveMgt.ConsumeLeave(
                        Rec."Employee No.",
                        Rec."Leave Type",
                        Rec."No. of Days",
                        rec."Approved Date",
                        Format(rec."Entry No."),
                        rec."From Date",
                        Rec."To Date"
                    );

                    // 🔹 Update status
                    Rec.Status := Rec.Status::Approved;
                    Rec."Approved By" := UserId;
                    Rec."Approved Date" := Today;

                    Rec.Modify();
                end;
            }
            action(Reject)
            {
                Caption = 'Reject';

                trigger OnAction()
                begin
                    Rec.Status := Rec.Status::Rejected;
                    Rec.Modify();
                end;
            }
        }
    }
}