defmodule Bagdock.Marketplace do
  @moduledoc "Marketplace API resources."

  @spec search(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def search(client, params \\ []), do: Bagdock.get(client, "/marketplace/search", params)

  @spec get_listing(Bagdock.client(), String.t()) :: {:ok, map()} | {:error, map()}
  def get_listing(client, id), do: Bagdock.get(client, "/marketplace/listings/#{id}")

  @spec create_rental(Bagdock.client(), map()) :: {:ok, map()} | {:error, map()}
  def create_rental(client, data), do: Bagdock.post(client, "/marketplace/rentals", data)

  @spec get_rental(Bagdock.client(), String.t()) :: {:ok, map()} | {:error, map()}
  def get_rental(client, id), do: Bagdock.get(client, "/marketplace/rentals/#{id}")
end
