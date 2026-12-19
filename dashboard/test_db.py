import streamlit as st
from db_connection import test_connection

st.title("IPL Moneyball - Database Test")

try:
    result = test_connection()

    st.success("MySQL connection successful!")

    st.write("Database:", result[0])
    st.write("MySQL version:", result[1])

except Exception as error:
    st.error(f"Connection failed: {error}")
