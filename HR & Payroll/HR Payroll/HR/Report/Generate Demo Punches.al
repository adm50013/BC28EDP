report 33066360 "Generate Demo Punches"
{
    ProcessingOnly = true;
    UsageCategory = Tasks;
    ApplicationArea = All;

    dataset
    {
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(FromDate; FromDate)
                    {
                        ApplicationArea = All;
                        Caption = 'From Date';
                    }

                    field(ToDate; ToDate)
                    {
                        ApplicationArea = All;
                        Caption = 'To Date';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        if FromDate = 0D then
            Error('From Date is required.');

        if ToDate = 0D then
            Error('To Date is required.');

        if ToDate < FromDate then
            Error('To Date cannot be less than From Date.');

        GeneratePunches(FromDate, ToDate);
    end;

    var
        FromDate: Date;
        ToDate: Date;



    // the below code is to generate attendance for demo purpuse 


    local procedure GeneratePunches(FromDate: Date; ToDate: Date)
    var
        Employee: Record Employee;
        Punch: Record "Employee Punch";
        WorkDate: Date;
        InDT: DateTime;
        OutDT: DateTime;
    begin
        Employee.Reset();

        if Employee.FindSet() then
            repeat
                WorkDate := FromDate;

                while WorkDate <= ToDate do begin

                    // Skip Sunday (optional)
                    if Date2DWY(WorkDate, 1) <> 7 then begin
                        Clear(Punch);
                        // IN Punch
                        Punch.Init();
                        Punch."Employee No." := Employee."No.";
                        Punch."Punch DateTime" := CreateDateTime(WorkDate, 085500T + Random(60000));
                        Punch.Validate("Punch DateTime");
                        Punch."Device SN" := 'NPSN2548HUTRS';
                        //Punch."Punch Type" := Punch."Punch Type"::IN;
                        Punch.Insert();
                        Clear(Punch);
                        // OUT Punch
                        Punch.Init();
                        Punch."Employee No." := Employee."No.";
                        Punch."Punch DateTime" := CreateDateTime(WorkDate, 170000T + Random(180000));
                        Punch.Validate("Punch DateTime");
                        Punch."Device SN" := 'NPSN2548HUTRS';
                        // Punch."Punch Type" := Punch."Punch Type"::OUT;
                        Punch.Insert();
                    end;

                    WorkDate += 1;
                end;

            until Employee.Next() = 0;

        Message('Demo punches generated successfully.');
    end;


}