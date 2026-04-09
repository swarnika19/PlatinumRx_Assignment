def convert_minutes(total_minutes):
    hours = total_minutes // 60
    minutes = total_minutes % 60
    time_str = ""
    if hours > 0:
        time_str += f"{hours} hr{'s' if hours > 1 else ''} "
    if minutes > 0:
        time_str += f"{minutes} minute{'s' if minutes > 1 else ''}"
    return time_str.strip()

print(convert_minutes(130))
print(convert_minutes(110))