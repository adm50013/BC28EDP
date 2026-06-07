table 33066370 "Salary Structure Header"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[100]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }


}