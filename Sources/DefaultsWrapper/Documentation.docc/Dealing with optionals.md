# Dealing with optionals

Every supported type can also be used as an optional.

## Overview

This applies to ``Defaults``, ``Preference``, ``SavedState``, ``LoadedState``, ``PublishedPreference``, ``DefaultsValue`` and ``DefaultObservable``. The behavior depends on the default value.

### If a non-`nil` default value is provided

- The value **is never `nil`**.
- It is the stored value, or the default value.
- Setting it to `nil` removes the value from the user's defaults database.

### If no default value is provided, or the default value is `nil`

- The value **can be `nil`**.
- It is the stored value, or `nil` if nothing is stored or registered for this key.
- Setting it to `nil` removes the value from the user's defaults database.
