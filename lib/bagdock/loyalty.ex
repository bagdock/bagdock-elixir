defmodule Bagdock.Loyalty do
  @moduledoc "Loyalty API resources."

  @spec list_members(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_members(client, params \\ []), do: Bagdock.get(client, "/loyalty/members", params)

  @spec get_member(Bagdock.client(), String.t()) :: {:ok, map()} | {:error, map()}
  def get_member(client, id), do: Bagdock.get(client, "/loyalty/members/#{id}")

  @spec award_points(Bagdock.client(), map()) :: {:ok, map()} | {:error, map()}
  def award_points(client, data), do: Bagdock.post(client, "/loyalty/points/award", data)

  @spec list_rewards(Bagdock.client(), keyword()) :: {:ok, map()} | {:error, map()}
  def list_rewards(client, params \\ []), do: Bagdock.get(client, "/loyalty/rewards", params)
end
