// table 33066375 "Payroll Year"
// {
//     DataClassification = CustomerContent;
//     fields
//     {
//         field(1; "Year Code"; Code[20])
//         {
//         }

//         field(2; "Year Start Date"; Date)
//         {
//         }

//         field(3; "Year End Date"; Date)
//         {
//         }

//         field(4; Closed; Boolean)
//         {
//         }
//     }

//     keys
//     {
//         key(PK; "Year Code")
//         {
//             Clustered = true;
//         }
//     }

//     trigger OnInsert()
//     begin
//         if "Year Code" = '' then
//             Error('Year Code must be generated');
//     end;
// }
table 33066375 "Payroll Year"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Year Code"; Code[20])
        {
            DataClassification = CustomerContent;
            Editable = false;
        }

        // field(2; "Year Start Date"; Date)
        // {
        //     DataClassification = CustomerContent;

        //     trigger OnValidate()
        //     begin
        //         GenerateYearValues();
        //     end;
        // }
        field(2; "Year Start Date"; Date)
        {
            trigger OnValidate()
            begin
                if "Year Start Date" = 0D then
                    exit;

                "Year End Date" :=
                    DMY2Date(31, 3, Date2DMY("Year Start Date", 3) + 1);

                "Year Code" :=
                    Format(Date2DMY("Year Start Date", 3)) + '-' +
                    Format(Date2DMY("Year End Date", 3));
            end;
        }

        field(3; "Year End Date"; Date)
        {
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(4; Closed; Boolean)
        {
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Year Code")
        {
            Clustered = true;
        }
    }

    local procedure GenerateYearValues()
    var
        StartYear: Integer;
        EndYear: Integer;
    begin
        if "Year Start Date" = 0D then
            exit;

        "Year End Date" := CalcDate('1Y-1D', "Year Start Date");

        StartYear := Date2DMY("Year Start Date", 3);
        EndYear := Date2DMY("Year End Date", 3);

        "Year Code" := Format(StartYear) + '-' + Format(EndYear);
    end;
}