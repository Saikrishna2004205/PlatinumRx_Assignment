

###############################################################################
# PYTHON PROBLEM 1: Convert Minutes to Human Readable Form
###############################################################################


def convert_minutes(mins):
    hrs = mins // 60
    rem = mins % 60
    
    if hrs > 0:
        return f"{hrs} hr{'s' if hrs>1 else ''} {rem} minutes"
    else:
        return f"{rem} minutes"

print(convert_minutes(130))
print(convert_minutes(110))

