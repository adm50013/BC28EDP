// page 33066380 "Payroll Year Card"
// {
//     PageType = Card;
//     SourceTable = "Payroll Year";
//     ApplicationArea = All;
//     UsageCategory = Documents;

//     layout
//     {
//         area(content)
//         {
//             group(General)
//             {
//                 field("Year Code"; Rec."Year Code")
//                 {
//                     Editable = false;
//                 }

//                 field("Year Start Date"; Rec."Year Start Date")
//                 {
//                     trigger OnValidate()
//                     begin
//                         UpdateYear();
//                     end;
//                 }

//                 field("Year End Date"; Rec."Year End Date")
//                 {
//                     Editable = false;
//                 }

//                 field(Closed; Rec.Closed)
//                 {
//                 }
//             }
//         }
//     }

//     actions
//     {
//         area(processing)
//         {
//             action("Create Year")
//             {
//                 Caption = 'Create';
//                 Promoted = true;
//                 PromotedCategory = Process;


//                 trigger OnAction()
//                 begin
//                     if Rec."Year Start Date" = 0D then
//                         Error('Start Date is required');

//                     if Rec."Year End Date" = 0D then
//                         Error('End Date is required');

//                     Message('Payroll Year Created');
//                 end;
//             }
//             action("Generate Salary Cycles")
//             {
//                 Caption = 'Generate Salary Cycles';
//                 Promoted = true;
//                 PromotedCategory = Process;

//                 trigger OnAction()
//                 begin
//                     GenerateSalaryCycles();
//                 end;
//             }
//         }
//     }

//     var
//         StartYear: Integer;
//         EndYear: Integer;

//     local procedure UpdateYear()
//     begin
//         if Rec."Year Start Date" = 0D then
//             exit;

//         Rec."Year End Date" := CalcDate('1Y-1D', Rec."Year Start Date");

//         StartYear := Date2DMY(Rec."Year Start Date", 3);
//         EndYear := Date2DMY(Rec."Year End Date", 3);

//         Rec."Year Code" := Format(StartYear) + '-' + Format(EndYear);
//     end;

//     local procedure GenerateSalaryCycles()
//     var
//         Cycle: Record "Payroll Salary Cycle";
//         StartDate: Date;
//         EndDate: Date;
//         CurrentDate: Date;
//         MonthNo: Integer;
//         YearNo: Integer;
//         CycleCode: Code[20];
//     begin
//         if Rec."Year Start Date" = 0D then
//             Error('Start Date required');

//         if Rec."Year End Date" = 0D then
//             Error('End Date required');

//         // 🔹 Delete existing cycles (optional)
//         Cycle.SetRange("Payroll Year Code", Rec."Year Code");
//         if Cycle.FindSet() then
//             Cycle.DeleteAll();

//         CurrentDate := Rec."Year Start Date";

//         while CurrentDate <= Rec."Year End Date" do begin

//             MonthNo := Date2DMY(CurrentDate, 2);
//             YearNo := Date2DMY(CurrentDate, 3);

//             StartDate := DMY2Date(1, MonthNo, YearNo);
//             EndDate := CalcDate('<CM>', StartDate);

//             if MonthNo < 10 then
//                 CycleCode := 'PAY-' + Format(YearNo) + '-0' + Format(MonthNo)
//             else
//                 CycleCode := 'PAY-' + Format(YearNo) + '-' + Format(MonthNo);


//             Cycle.Init();
//             Cycle."Cycle Code" := CycleCode;
//             Cycle."Payroll Year Code" := Rec."Year Code";
//             Cycle."Month No." := MonthNo;
//             Cycle."Year" := YearNo;
//             Cycle."Start Date" := StartDate;
//             Cycle."End Date" := EndDate;
//             Cycle.Insert();

//             // Move to next month
//             CurrentDate := CalcDate('<1M>', CurrentDate);
//         end;

//         Message('Salary Cycles Created Successfully');
//     end;
// }
page 33066380 "Payroll Year Card"
{
    PageType = Card;
    SourceTable = "Payroll Year";
    ApplicationArea = All;
    DelayedInsert = true;
    UsageCategory = Documents;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Year Code"; Rec."Year Code")
                {
                }

                field("Year Start Date"; Rec."Year Start Date")
                {
                }

                field("Year End Date"; Rec."Year End Date")
                {
                }

                field(Closed; Rec.Closed)
                {
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(CreateYear)
            {
                Caption = 'Create';
                Image = Add;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()

                var
                    PayrollYear: Record "Payroll Year";
                begin
                    Rec.TestField("Year Start Date");
                    Rec.TestField("Year End Date");

                    PayrollYear.Reset();
                    if PayrollYear.Get(Rec."Year Code") then
                        Rec.Modify(true)
                    else
                        Rec.Insert(true);

                    Message('Payroll Year %1 saved successfully.', Rec."Year Code");
                end;

            }

            action(GenerateSalaryCycles)
            {
                Caption = 'Generate Salary Cycles';
                Image = Create;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                begin
                    GenerateSalaryCyclesInternal();
                end;
            }
        }
    }

    local procedure GenerateSalaryCyclesInternal()
    var
        Cycle: Record "Payroll Salary Cycle";
        LoopMonth: Date;
        MonthStart: Date;
        MonthEnd: Date;
        MonthNo: Integer;
        YearNo: Integer;
        CycleCode: Code[20];
    begin
        Rec.TestField("Year Start Date");
        Rec.TestField("Year End Date");
        Rec.TestField("Year Code");

        // Delete existing cycles for the year
        Cycle.SetRange("Payroll Year Code", Rec."Year Code");
        Cycle.DeleteAll(true);

        // 🔒 Anchor loop to first day of starting month
        LoopMonth :=
            DMY2Date(
                1,
                Date2DMY(Rec."Year Start Date", 2),
                Date2DMY(Rec."Year Start Date", 3)
            );

        while LoopMonth <= Rec."Year End Date" do begin

            MonthNo := Date2DMY(LoopMonth, 2);
            YearNo := Date2DMY(LoopMonth, 3);

            MonthStart := LoopMonth;
            MonthEnd := CalcDate('<CM>', MonthStart);

            // Clamp to payroll year boundaries
            if MonthStart < Rec."Year Start Date" then
                MonthStart := Rec."Year Start Date";

            if MonthEnd > Rec."Year End Date" then
                MonthEnd := Rec."Year End Date";

            // CycleCode :=
            //     'PAY-' + Format(YearNo) + '-' +
            //     PadStr(Format(MonthNo), 2, '0');
            CycleCode := 'PAY-' + Format(YearNo) + '-' + UpperCase(Format(LoopMonth, 0, '<Month Text,3>'));
            Cycle.Init();
            Cycle."Cycle Code" := CycleCode;
            Cycle."Payroll Year Code" := Rec."Year Code";
            Cycle."Month No." := MonthNo;
            Cycle."Year" := YearNo;
            Cycle."Start Date" := MonthStart;
            Cycle."End Date" := MonthEnd;
            Cycle.Insert(true);

            // ✅ Move cleanly to next month
            LoopMonth := CalcDate('<1M>', LoopMonth);
        end;

        Message('Salary cycles generated successfully.');
    end;

}
