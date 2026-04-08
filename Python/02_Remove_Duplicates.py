###############################################################################
# PYTHON PROBLEM 2) You are given a string, remove all the duplicates and print the unique string.Use loop in the python.
###############################################################################

def remove_duplicates(s):
    unique_chars = []
    for char in s:
        if char not in unique_chars:
            unique_chars.append(char)
    return ''.join(unique_chars)

print(remove_duplicates("hello"))
print(remove_duplicates("programming"))

#solutins of the problems are given above. You can run the code to see the results.
