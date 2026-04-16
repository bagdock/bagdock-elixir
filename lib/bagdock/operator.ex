defmodule Bagdock.Operator do
  @moduledoc "Operator API resources."

  @spec list_facilities(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_facilities(client, params \\ []), do: Bagdock.get(client, "/operator/facilities", params)

  @spec get_facility(Bagdock.client(), String.t()) :: {:ok, map()} | {:error, map()}
  def get_facility(client, id), do: Bagdock.get(client, "/operator/facilities/#{id}")

  @spec list_contacts(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_contacts(client, params \\ []), do: Bagdock.get(client, "/operator/contacts", params)

  @spec create_contact(Bagdock.client(), map()) :: {:ok, map()} | {:error, map()}
  def create_contact(client, data), do: Bagdock.post(client, "/operator/contacts", data)

  @spec list_listings(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_listings(client, params \\ []), do: Bagdock.get(client, "/operator/listings", params)

  @spec list_tenancies(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_tenancies(client, params \\ []), do: Bagdock.get(client, "/operator/tenancies", params)

  @spec list_units(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_units(client, params \\ []), do: Bagdock.get(client, "/operator/units", params)

  @spec list_invoices(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_invoices(client, params \\ []), do: Bagdock.get(client, "/operator/invoices", params)
end
