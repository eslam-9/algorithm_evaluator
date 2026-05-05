def recursive_fibonacci(n):
    if n <= 1:
        return n
    return recursive_fibonacci(n-1) + recursive_fibonacci(n-2)

def my_algorithm(arr):
    n = len(arr)
    return recursive_fibonacci(n)