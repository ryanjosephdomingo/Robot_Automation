import requests
import json

def remove_shortest_string(name):
    string_list = name.split(' ')
    if len(string_list) > 2:
        string_list.remove(min(string_list, key=len))
    return string_list

def get_users():
    users = requests.get(
        'https://jsonplaceholder.typicode.com/users',
        verify=False
    ).json()

    for user in users:
        name = remove_shortest_string(user['name'])
        user['first_name'] = name[0]
        user['last_name'] = name[1]
        user.pop('name')
        print(json.dumps(user, indent=4))

    return users