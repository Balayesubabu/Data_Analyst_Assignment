def convert_minutes(minutes):
    hours = minutes // 60
    mins = minutes % 60
    hr_text = "hr" if hours == 1 else "hrs"
    min_text = "minute" if mins == 1 else "minutes"
    return f"{hours} {hr_text} {mins} {min_text}"

print(convert_minutes(110))
